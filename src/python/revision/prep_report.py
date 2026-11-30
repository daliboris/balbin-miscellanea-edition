"""Collect data for the editors' report: findings with parts, yellow highlights, stats, footnote dot edits.

usage: prep_report.py <book-dir> <unpacked-dir> <findings.json> <out report.json> [dots_log.tsv]
"""
import os, sys, json, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from docxmodel import Model, q
sys.stdout.reconfigure(encoding='utf-8')
book = json.load(open(os.path.join(sys.argv[1], 'book.json'), encoding='utf-8'))
m = Model(sys.argv[2])
findings = json.load(open(sys.argv[3], encoding='utf-8'))
# chapter per body unit
# part per body unit: a paragraph matching one of book.json 'parts' starts a new part
chap, cur, note_unit = {}, book['parts_start'], {}
PARTS = book['parts']
for i, u in enumerate(m.units):
    if u.kind != 'body': continue
    t = u.key.strip()
    for pat, name in PARTS:
        if re.search(pat, t):
            cur = name
    chap[i] = cur
    for off, n in u.refs: note_unit[n] = i
order = {c: k for k, c in enumerate(dict.fromkeys(chap.values()))}
for f in findings:
    if f['kind'] == 'body':
        ui = f['order'] // 100000
    else:
        ui = note_unit.get(f['note'], 0)
    f['chapter'] = chap.get(ui, '?')
    f['sort'] = [order.get(f['chapter'], 99), ui, f['order'] % 100000 if f['kind'] == 'body' else 50000 + (f['note'] or 0)]
findings.sort(key=lambda f: f['sort'])
# yellow highlights (contiguous runs within a paragraph)
yellow = []
for i, u in enumerate(m.units):
    buf, start = '', None
    spans = []
    for r, a, b in u.segs:
        h = r.find(q('rPr') + '/' + q('highlight'))
        if h is not None and h.get(q('val')) == 'yellow':
            buf += u.text[a:b]
            if start is None: start = a
        elif buf:
            spans.append((start, buf)); buf, start = '', None
    if buf: spans.append((start, buf))
    for s, t in spans:
        if not t.strip(): continue
        if u.kind == 'body':
            yellow.append(dict(page=m.page_at(u, s), note=None, near=m.last_note_before(u, s), text=t.strip(), chapter=chap.get(i, '?')))
        else:
            yellow.append(dict(page=m.page_at(u, 0), note=u.note, near=None, text=t.strip(), chapter=chap.get(note_unit.get(u.note, 0), '?')))
yellow.sort(key=lambda y: (int(y['page']) if y['page'].isdigit() else 0, y['note'] or y['near'] or 0))
xml = open(sys.argv[2] + '/word/document.xml', encoding='utf-8').read()
fxml = open(sys.argv[2] + '/word/footnotes.xml', encoding='utf-8').read()
stats = dict(notes=len(m.fnum), marg=sum(1 for u in m.units if u.kind == 'note' and u.key.strip().startswith('Marg')),
             comments=xml.count('<w:commentRangeStart'), ins=xml.count('<w:ins ') + fxml.count('<w:ins '),
             dels=xml.count('<w:del ') + fxml.count('<w:del '))
dots = None
if len(sys.argv) > 5 and os.path.exists(sys.argv[5]):
    log = [l.rstrip('\n').split('\t') for l in open(sys.argv[5], encoding='utf-8') if l.strip()]
    dots = dict(marg=sum(1 for x in log if x[1] == 'Marg. -.'), cit=sum(1 for x in log if x[1] == 'Cit. +.'),
                pozn=sum(1 for x in log if x[1] == 'Pozn. +.'), kept=[x for x in log if 'ponechána' in x[1]],
                skipped=[x for x in log if 'NEUPRAVENO' in x[1] or 'bez návěští' in x[1]])
json.dump(dict(findings=findings, yellow=yellow, stats=stats, chapters=list(order), dots=dots),
          open(sys.argv[4], 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(stats, 'findings', len(findings), 'yellow', len(yellow))
