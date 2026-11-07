"""Compare the text of a translation DOCX with the TEI produced from it.

The check is meant as a regression test of the DOCX -> TEI conversion
(``bcl:translation-xml-to-tei``): every difference in the wording of the main
text or of the notes is reported with the original page number ([n] markers in
the DOCX) and the DOCX footnote number, so it can be traced back in Word.

Only the Python standard library is used.

What is compared
  * main text: DOCX body paragraphs vs. TEI ``p``, ``head``, ``titlePart``,
    ``quote`` and ``cit/bibl`` outside notes, word by word; page markers,
    footnote references, ``pb`` and Word comments are ignored; ``supplied``
    is rendered in square brackets as in the DOCX;
  * notes: DOCX footnote paragraphs (incl. ``Marg.:`` margin notes) vs. TEI
    ``note/p`` and ``note[@place='margin']``, paragraph by paragraph.

Whitespace-only differences (no-break spaces turned into spaces, doubled
spaces) are counted, and listed only with ``--whitespace``.

Exit code: 0 = no text differences, 1 = differences found, 2 = usage error.
"""
import argparse
import difflib
import re
import sys
import unicodedata
import zipfile
import xml.etree.ElementTree as ET

W = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'
T = 'http://www.tei-c.org/ns/1.0'


def w(tag):
    return f'{{{W}}}{tag}'


def t(tag):
    return f'{{{T}}}{tag}'


def local(el):
    return el.tag.rsplit('}', 1)[-1] if isinstance(el.tag, str) else ''


# ---------------------------------------------------------------- DOCX
def docx_paragraph(p, refs):
    """Visible text of a w:p; footnote references become ⟦n⟧ (numbered in order)."""
    out = []

    def walk(el, deleted):
        tag = el.tag
        if tag == w('del'):
            deleted = True
        if tag == w('r') and not deleted:
            for c in el:
                if c.tag == w('t'):
                    out.append(c.text or '')
                elif c.tag == w('tab'):
                    out.append('\t')
                elif c.tag in (w('br'), w('cr')):
                    out.append('/')
                elif c.tag == w('noBreakHyphen'):
                    out.append('-')
                elif c.tag == w('footnoteReference'):
                    refs.append(c.get(w('id')))
                    out.append('⟦%d⟧' % len(refs))
            return
        for c in el:
            walk(c, deleted)

    walk(p, False)
    return ''.join(out)


def read_docx(path):
    with zipfile.ZipFile(path) as z:
        doc = ET.fromstring(z.read('word/document.xml'))
        fn = ET.fromstring(z.read('word/footnotes.xml'))
    refs = []
    paras = [docx_paragraph(p, refs) for p in doc.find(w('body')).iter(w('p'))]
    number = {fid: i + 1 for i, fid in enumerate(refs)}
    notes = []
    for f in fn.findall(w('footnote')):
        if f.get(w('type')) or f.get(w('id')) not in number:
            continue
        for p in f.iter(w('p')):
            text = docx_paragraph(p, [])
            if text.strip():
                notes.append((number[f.get(w('id'))], text))
    notes.sort(key=lambda x: x[0])
    return paras, notes


# ---------------------------------------------------------------- TEI
def tei_text(el):
    """Text of a TEI element; nested notes/apps are skipped, indentation dropped."""
    out = []

    def ok(s):
        return s and not (not s.strip() and '\n' in s)

    def walk(e, top):
        name = local(e)
        if not top and name in ('note', 'app'):
            # a note stands where the DOCX has a footnote reference (a token boundary)
            if name == 'note':
                out.append(' ')
            return
        if name == 'supplied':
            out.append('[')
        if name == 'lb':
            out.append('/')
        if name != 'pb' and ok(e.text):
            out.append(e.text)
        for c in e:
            walk(c, False)
            if ok(c.tail):
                out.append(c.tail)
        if name == 'supplied':
            out.append(']')

    walk(el, True)
    return ''.join(out)


def read_tei(path):
    root = ET.parse(path).getroot()
    text = root.find(f'.//{t("text")}')
    paras, notes = [], []

    def walk(e, in_note, parent):
        name = local(e)
        if name == 'app':
            return
        if name == 'note':
            if e.get('place') == 'margin':
                notes.append('Marg.: ' + tei_text(e))
            else:
                ps = e.findall(t('p'))
                notes.extend(tei_text(p) for p in ps) if ps else notes.append(tei_text(e))
            # notes inside notes do not occur; keep walking for completeness
            for c in e:
                walk(c, True, name)
            return
        if not in_note and (name in ('p', 'head', 'titlePart', 'quote') or (name == 'bibl' and parent == 'cit')):
            paras.append(tei_text(e))
        for c in e:
            walk(c, in_note, name)

    walk(text, False, '')
    return paras, notes


# ---------------------------------------------------------------- compare
def norm(s):
    return unicodedata.normalize('NFC', s)


def key(s):
    return re.sub(r'\s+', ' ', norm(s).replace('\xa0', ' ')).strip()


def words_docx(paras):
    """Words of the DOCX body with (page, last footnote number) for each word."""
    page, note, out = '?', 0, []
    for p in paras:
        for tok in re.findall(r'⟦\d+⟧|\[\d+\*?\]|\S+', re.sub(r'⟦(\d+)⟧', r' ⟦\1⟧ ', norm(p).replace('\xa0', ' '))):
            m = re.fullmatch(r'\[(\d+\*?)\]', tok)
            if m:
                page = m.group(1)
            elif re.fullmatch(r'⟦(\d+)⟧', tok):
                note = int(tok[1:-1])
            else:
                out.append((tok, page, note))
    return out


def words_tei(paras):
    return [tok for p in paras for tok in norm(p).replace('\xa0', ' ').split()]


def compare(docx, tei, show_ws, context=6):
    dparas, dnotes = read_docx(docx)
    tparas, tnotes = read_tei(tei)
    lines, n_text = [], 0

    # main text
    dw = words_docx(dparas)
    tw = words_tei(tparas)
    sm = difflib.SequenceMatcher(None, [x[0] for x in dw], tw, autojunk=False)
    main = []
    for op, a1, a2, b1, b2 in sm.get_opcodes():
        if op == 'equal':
            continue
        i = min(a1, len(dw) - 1)
        before = ' '.join(x[0] for x in dw[max(0, a1 - context):a1])
        after = ' '.join(x[0] for x in dw[a2:a2 + context])
        main.append((dw[i][1], dw[i][2], ' '.join(x[0] for x in dw[a1:a2]), ' '.join(tw[b1:b2]), before, after))
    n_text += len(main)

    # notes
    sm = difflib.SequenceMatcher(None, [key(x[1]) for x in dnotes], [key(x) for x in tnotes], autojunk=False)
    changed, missing, extra, ws = [], [], [], []
    for op, a1, a2, b1, b2 in sm.get_opcodes():
        if op == 'equal':
            for (n, a), b in zip(dnotes[a1:a2], tnotes[b1:b2]):
                if norm(a).strip() != norm(b).strip():
                    ws.append((n, a, b))
        elif op == 'replace' and a2 - a1 == b2 - b1:
            changed.extend((n, a, b) for (n, a), b in zip(dnotes[a1:a2], tnotes[b1:b2]))
        else:
            missing.extend(dnotes[a1:a2])
            extra.extend(tnotes[b1:b2])
    n_text += len(changed) + len(missing) + len(extra)

    lines.append('# DOCX → TEI conversion check\n')
    lines.append(f'- DOCX: `{docx}`\n- TEI: `{tei}`\n')
    lines.append(f'- main text: {len(dparas)} DOCX paragraphs, {len(tparas)} TEI blocks, {len(main)} differences')
    lines.append(f'- notes: {len(dnotes)} DOCX note paragraphs, {len(tnotes)} TEI note paragraphs; '
                 f'{len(changed)} changed, {len(missing)} only in DOCX, {len(extra)} only in TEI, '
                 f'{len(ws)} whitespace-only\n')

    lines.append('## Main text\n')
    lines.append('| page | after note | DOCX | TEI | context |')
    lines.append('|---|---|---|---|---|')
    for page, note, a, b, before, after in main:
        cell = lambda s: (s[:300] + '…' if len(s) > 300 else s).replace('|', '\\|')
        lines.append(f'| [{page}] | {note} | {cell(a)} | {cell(b)} | …{cell(before)} «{cell(a)}» {cell(after)}… |')

    lines.append('\n## Notes – changed text\n')
    for n, a, b in changed:
        lines.append(f'### note {n}\n')
        for op, a1, a2, b1, b2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
            if op != 'equal':
                lines.append(f'- {op}: DOCX `{a[max(0, a1 - 20):a2 + 20]}` → TEI `{b[b1:b2]}`')
        lines.append('')
    lines.append('## Notes – only in DOCX\n')
    lines.extend(f'- note {n}: {a}' for n, a in missing)
    lines.append('\n## Notes – only in TEI\n')
    lines.extend(f'- {b}' for b in extra)
    if show_ws:
        lines.append('\n## Notes – whitespace-only differences\n')
        lines.extend(f'- note {n}: `{a!r}` → `{b!r}`' for n, a, b in ws)
    return '\n'.join(lines) + '\n', n_text


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    ap.add_argument('docx', help='source DOCX')
    ap.add_argument('tei', help='TEI produced from the DOCX')
    ap.add_argument('-o', '--output', help='Markdown report (default: stdout)')
    ap.add_argument('--whitespace', action='store_true', help='also list whitespace-only differences in notes')
    args = ap.parse_args(argv)
    report, n = compare(args.docx, args.tei, args.whitespace)
    if args.output:
        with open(args.output, 'w', encoding='utf-8') as f:
            f.write(report)
    else:
        sys.stdout.reconfigure(encoding='utf-8')
        sys.stdout.write(report)
    print(f'{n} text differences', file=sys.stderr)
    return 1 if n else 0


if __name__ == '__main__':
    sys.exit(main())
