"""Insert review comments (findings.py of a book) into an unpacked DOCX and export finding locations as JSON.

usage: annotate.py <book-dir> <unpacked-dir> <out-json>
The unpacked directory is modified in place: run it on a copy.
"""
import os, sys, json, copy, random, re
from datetime import datetime, timezone
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, sys.argv[1])
sys.stdout.reconfigure(encoding='utf-8')
from lxml import etree
from docxmodel import Model, W, q, run_text
from findings import F, CATS

root = sys.argv[2]
m = Model(root)
W14 = 'http://schemas.microsoft.com/office/word/2010/wordml'
W15 = 'http://schemas.microsoft.com/office/word/2012/wordml'
W16CID = 'http://schemas.microsoft.com/office/word/2016/wordml/cid'
AUTHOR, INITIALS = 'Claude (kontrola)', 'CL'
DATE = datetime.now(timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')

parser = etree.XMLParser(huge_tree=True)
cpath = root + '/word/comments.xml'
ctree = etree.parse(cpath, parser)
extree = etree.parse(root + '/word/commentsExtended.xml', parser)
idtree = etree.parse(root + '/word/commentsIds.xml', parser)
next_id = max(int(c.get(q('id'))) for c in ctree.getroot()) + 1
used_para = {e.get(f'{{{W15}}}paraId') for e in extree.getroot()}


def new_hex():
    while True:
        h = '%08X' % random.randint(0x10000000, 0x7FFFFFFE)
        if h not in used_para:
            used_para.add(h)
            return h


def segs_of(p):
    segs, text = [], ''
    for r in p.iter(q('r')):
        if any(a.tag == q('del') for a in r.iterancestors()):
            continue
        if r.find(q('footnoteReference')) is not None or r.find(q('footnoteRef')) is not None:
            continue
        t = run_text(r)
        if t:
            segs.append((r, len(text), len(text) + len(t)))
            text += t
    return segs, text.replace('\xa0', ' ')


def split_run(r, at):
    """Split run r at character offset `at` (relative to run); return the second run."""
    ts = [c for c in r if c.tag == q('t')]
    if len(ts) != 1 or any(c.tag in (q('tab'), q('br'), q('cr')) for c in r):
        return None
    t = ts[0]
    text = t.text or ''
    r2 = copy.deepcopy(r)
    t.text = text[:at]
    t2 = [c for c in r2 if c.tag == q('t')][0]
    t2.text = text[at:]
    for x in (t, t2):
        x.set('{http://www.w3.org/XML/1998/namespace}space', 'preserve')
    r.addnext(r2)
    return r2


def top_child(p, el):
    while el.getparent() is not p:
        el = el.getparent()
    return el


def mark(p, s, e, cid):
    segs, _ = segs_of(p)
    first = last = None
    for r, a, b in segs:
        if a <= s < b:
            if s > a:
                r2 = split_run(r, s - a)
                if r2 is not None:
                    segs, _ = segs_of(p)
                    break
    segs, _ = segs_of(p)
    for r, a, b in segs:
        if a < e <= b and e < b:
            split_run(r, e - a)
            break
    segs, _ = segs_of(p)
    for r, a, b in segs:
        if b > s and a < e:
            first = first if first is not None else r
            last = r
    if first is None:
        return False
    first.addprevious(etree.Element(q('commentRangeStart'), {q('id'): str(cid)}))
    last.addnext(etree.Element(q('commentRangeEnd'), {q('id'): str(cid)}))
    ref = etree.Element(q('r'))
    rpr = etree.SubElement(ref, q('rPr'))
    etree.SubElement(rpr, q('rStyle'), {q('val'): 'Odkaznakoment'})
    etree.SubElement(ref, q('commentReference'), {q('id'): str(cid)})
    top_child(p, last.getnext()).addnext(ref)
    return True


fid_of = {num: fid for fid, num in m.fnum.items()}


def mark_ref(num, cid):
    """Wrap the body run holding the reference mark of footnote `num` in a comment range."""
    fid = fid_of.get(num)
    for r in m.doc.getroot().iter(q('r')):
        ref = r.find(q('footnoteReference'))
        if ref is not None and ref.get(q('id')) == fid:
            p = next(a for a in r.iterancestors() if a.tag == q('p'))
            r.addprevious(etree.Element(q('commentRangeStart'), {q('id'): str(cid)}))
            r.addnext(etree.Element(q('commentRangeEnd'), {q('id'): str(cid)}))
            cr = etree.Element(q('r'))
            etree.SubElement(etree.SubElement(cr, q('rPr')), q('rStyle'), {q('val'): 'Odkaznakoment'})
            etree.SubElement(cr, q('commentReference'), {q('id'): str(cid)})
            top_child(p, r.getnext()).addnext(cr)
            return True
    return False


def add_comment(cid, text):
    para = new_hex()
    c = etree.SubElement(ctree.getroot(), q('comment'),
                         {q('id'): str(cid), q('author'): AUTHOR, q('date'): DATE, q('initials'): INITIALS})
    pe = etree.SubElement(c, q('p'), {f'{{{W14}}}paraId': para, f'{{{W14}}}textId': '77777777'})
    ppr = etree.SubElement(pe, q('pPr'))
    etree.SubElement(ppr, q('pStyle'), {q('val'): 'Textkomente'})
    r0 = etree.SubElement(pe, q('r'))
    etree.SubElement(etree.SubElement(r0, q('rPr')), q('rStyle'), {q('val'): 'Odkaznakoment'})
    etree.SubElement(r0, q('annotationRef'))
    r1 = etree.SubElement(pe, q('r'))
    t = etree.SubElement(r1, q('t'))
    t.text = text
    t.set('{http://www.w3.org/XML/1998/namespace}space', 'preserve')
    etree.SubElement(extree.getroot(), f'{{{W15}}}commentEx', {f'{{{W15}}}paraId': para, f'{{{W15}}}done': '0'})
    etree.SubElement(idtree.getroot(), f'{{{W16CID}}}commentId',
                     {f'{{{W16CID}}}paraId': para, f'{{{W16CID}}}durableId': new_hex()})


out = []
# resolve all hits first (offsets in the untouched model)
jobs = []
for f in F:
    cat, anchor, issue, fix = f[:4]
    opt = f[4] if len(f) > 4 else {}
    if opt.get('skip'):
        continue
    hits = m.find(anchor)
    u, s, e = hits[opt.get('occ', 0)]
    page = m.page_at(u, s)
    note = u.note if u.kind == 'note' else None
    near = m.last_note_before(u, s) if u.kind == 'body' else None
    ctx = (u.key[max(0, s - 70):s], u.key[s:e], u.key[e:e + 70])
    jobs.append((u, anchor, cat, issue, fix))
    out.append(dict(cat=cat, catname=CATS[cat], anchor=anchor, issue=issue, fix=fix, kind=u.kind,
                    page=page, note=note, near=near, ctx=ctx, order=m.units.index(u) * 100000 + s))

failed = []
for (u, anchor, cat, issue, fix), rec in zip(jobs, out):
    _, text = segs_of(u.p)
    s = rec['order'] % 100000          # offset from the model; marks add no text
    if text[s:s + len(anchor)] != anchor.replace('\xa0', ' '):
        s = -1
    msg = f'[{CATS[cat]}] {issue}' + (f' → {fix}' if fix else '')
    cid = next_id
    if u.kind == 'note':
        # Word allows comments only in the main story: anchor at the footnote reference mark
        msg = f'Pozn. {u.note}, úsek „{anchor}“: ' + msg
        ok = s >= 0 and mark_ref(u.note, cid)
    else:
        ok = s >= 0 and mark(u.p, s, s + len(anchor), cid)
    if ok:
        add_comment(cid, msg)
        rec['comment_id'] = cid
        next_id += 1
    else:
        failed.append(anchor)

for tree, name in ((m.doc, 'document.xml'), (m.fn, 'footnotes.xml'), (ctree, 'comments.xml'),
                   (extree, 'commentsExtended.xml'), (idtree, 'commentsIds.xml')):
    tree.write(f'{root}/word/{name}', xml_declaration=True, encoding='UTF-8', standalone=True)

out.sort(key=lambda r: r['order'])
json.dump(out, open(sys.argv[3], 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('comments added', len(out) - len(failed), 'failed', failed)
