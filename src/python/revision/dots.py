"""Footnote punctuation as tracked changes (rules from the 2nd review round of MM_II 00-19):
- segments starting with "Pozn." or "Cit.": add a final period unless they end with other punctuation;
- segments starting with "Marg.": remove the final period (other punctuation stays).
A segment runs from a label to the next label (labels may also start mid-paragraph).
Periods that belong to an ordinal (Roman numeral) or an abbreviation are not removed; such cases are logged.

Footnotes listed in book.json "dots_exclude" are left unchanged.

usage: dots.py <book-dir> <unpacked-dir> <log.tsv>
The unpacked directory is modified in place: run it on a copy.
"""
import os, sys, re, copy, json
from datetime import datetime, timezone
sys.stdout.reconfigure(encoding="utf-8")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lxml import etree
from docxmodel import Model, q, run_text

root = sys.argv[2]
m = Model(root)
AUTH = 'Claude (kontrola)'
DATE = datetime.now(timezone.utc).strftime('%Y-%m-%dT00:00:00Z')
book = json.load(open(os.path.join(sys.argv[1], 'book.json'), encoding='utf-8'))
XML_SPACE = '{http://www.w3.org/XML/1998/namespace}space'
rid = [900000]


def nid():
    rid[0] += 1
    return str(rid[0])


LAB = re.compile(r'(?:(?<=^)|(?<=\s))(Marg\.|Cit\.|Pozn\.?)(?=[\s:]|$)')
# label at paragraph start, or a label in the middle preceded by sentence end
MID = re.compile(r'(?<=[.?!)\]“])\s+(Marg\.:|Cit\.:|Pozn\.? ?(?:překl\.?)?[^:]{0,25}:)')
ABBR = re.compile(r'(?:\b[IVXLC]+|\b[A-Za-zÁ-ž]|\batd|\bapod|\baj|\bsv|\btj|\bkap|\bkn|\bs|\bf|\br|\bfol|\bsrov|\bpozn)\.$')
ENDP = '.?!…;:,'
QUOTES = '“”"’»'


def fn_units():
    out = {}
    for u in m.units:
        if u.kind == 'note':
            out.setdefault(u.note, []).append(u)
    return out


def clean_rpr(rpr):
    if rpr is None:
        return None
    r = copy.deepcopy(rpr)
    for tag in ('rStyle', 'i', 'iCs', 'highlight', 'vertAlign', 'rPrChange', 'ins', 'del', 'u', 'color'):
        for e in r.findall(q(tag)):
            r.remove(e)
    return r if len(r) else None


def top_child(p, el):
    while el.getparent() is not p:
        el = el.getparent()
    return el


def add_period(u):
    r = u.segs[-1][0]
    ins = etree.Element(q('ins'), {q('id'): nid(), q('author'): AUTH, q('date'): DATE})
    nr = etree.SubElement(ins, q('r'))
    rpr = clean_rpr(r.find(q('rPr')))
    if rpr is not None:
        nr.append(rpr)
    t = etree.SubElement(nr, q('t'))
    t.text = '.'
    top_child(u.p, r).addnext(ins)


def remove_char(u, off):
    """Mark the character at text offset `off` of unit u as a tracked deletion."""
    for r, a, b in u.segs:
        if a <= off < b:
            break
    else:
        raise ValueError('offset out of range')
    if any(c.tag in (q('tab'), q('br'), q('cr')) for c in r) or len(r.findall(q('t'))) != 1:
        raise ValueError('complex run')
    if any(x.tag == q('ins') for x in r.iterancestors()):
        raise ValueError('inside insertion')
    t = r.find(q('t'))
    text = t.text or ''
    k = off - a
    assert text[k] == '.', (u.note, text, k)
    rpr = r.find(q('rPr'))
    parent = r.getparent()
    idx = parent.index(r)
    new = []
    if text[:k]:
        r1 = copy.deepcopy(r); t1 = r1.find(q('t')); t1.text = text[:k]; t1.set(XML_SPACE, 'preserve'); new.append(r1)
    d = etree.Element(q('del'), {q('id'): nid(), q('author'): AUTH, q('date'): DATE})
    dr = etree.SubElement(d, q('r'))
    if rpr is not None:
        dr.append(copy.deepcopy(rpr))
    dt = etree.SubElement(dr, q('delText')); dt.text = '.'
    new.append(d)
    if text[k + 1:]:
        r3 = copy.deepcopy(r); t3 = r3.find(q('t')); t3.text = text[k + 1:]; t3.set(XML_SPACE, 'preserve'); new.append(r3)
    parent.remove(r)
    for i, e in enumerate(new):
        parent.insert(idx + i, e)


log = []
# e.g. a marginal note and an unlabelled expansion in one paragraph: left for the editors
EXCLUDE = {int(k): v for k, v in book.get('dots_exclude', {}).items()}
for num, units in sorted(fn_units().items()):
    if num in EXCLUDE:
        log.append((num, 'NEUPRAVENO – ' + EXCLUDE[num], units[0].key.strip()[:70]))
        continue
    # split every unit into labelled pieces: (label, unit, start, end)
    pieces = []
    for u in units:
        t = u.key
        if not t.strip():
            continue
        starts = []
        mm = re.match(r'\s*(Marg\.|Cit\.|Pozn\.?)', t)
        if mm:
            starts.append((mm.start(1), mm.group(1)))
        for x in MID.finditer(t):
            lab = x.group(1)
            starts.append((x.start(1), 'Marg.' if lab.startswith('Marg') else 'Cit.' if lab.startswith('Cit') else 'Pozn.'))
        if not starts:
            if pieces:   # continuation paragraph of the previous segment
                pieces[-1][3].append((u, 0, len(t)))
            else:
                log.append((num, 'bez návěští – beze změny', t.strip()[:70]))
            continue
        if starts[0][0] > len(t) - len(t.lstrip()) and pieces:
            pieces[-1][3].append((u, 0, starts[0][0]))
        for i, (s, lab) in enumerate(starts):
            e = starts[i + 1][0] if i + 1 < len(starts) else len(t)
            pieces.append([lab[:4], num, None, [(u, s, e)]])
    for lab, _, _, spans in pieces:
        u, s, e = spans[-1]
        seg = u.key[s:e]
        core = seg.rstrip()
        if not core:
            continue
        end = s + len(core)          # offset after the last non-space char
        last = core[-1]
        tail = core[-60:]
        if lab == 'Marg':
            if last != '.' or core.endswith('...'):
                continue
            if ABBR.search(core):
                log.append((num, 'Marg. – tečka ponechána (řadová číslovka / zkratka)', tail))
                continue
            try:
                remove_char(u, end - 1)
                log.append((num, 'Marg. -.', tail))
            except ValueError as ex:
                log.append((num, f'Marg. – NEUPRAVENO ({ex})', tail))
        else:
            name = 'Cit.' if lab == 'Cit.' else 'Pozn.'
            if last in ENDP:
                continue
            if last in QUOTES and len(core) > 1 and core.rstrip(QUOTES)[-1:] in '.?!':
                continue
            if end != len(u.key.rstrip()) or u is not spans[-1][0]:
                log.append((num, f'{name} – NEUPRAVENO (úsek končí uprostřed odstavce)', tail))
                continue
            add_period(u)
            log.append((num, f'{name} +.', tail))

m.fn.write(f'{root}/word/footnotes.xml', xml_declaration=True, encoding='UTF-8', standalone=True)
import collections
print(collections.Counter(x[1] for x in log))
with open(sys.argv[3], 'w', encoding='utf-8') as f:
    for x in log:
        f.write('\t'.join(map(str, x)) + '\n')
