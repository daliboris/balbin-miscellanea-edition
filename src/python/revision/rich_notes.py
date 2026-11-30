"""Dump footnote paragraphs with italics: runs as JSON (input of bib_build.py) and a text listing with *...*.

usage: rich_notes.py <unpacked-dir> <out rich.json> <out notes.txt>
"""
import os, sys, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.stdout.reconfigure(encoding='utf-8')
from docxmodel import Model, q
m = Model(sys.argv[1])
data = []
def italic(r):
    rpr = r.find(q('rPr'))
    if rpr is None: return False
    i = rpr.find(q('i'))
    if i is not None and i.get(q('val')) not in ('0', 'false'): return True
    st = rpr.find(q('rStyle'))
    return st is not None and 'kurz' in (st.get(q('val')) or '').lower()
for u in m.units:
    if u.kind != 'note': continue
    rs = []
    for r, a, b in u.segs:
        t = u.text[a:b]
        if rs and rs[-1][1] == italic(r): rs[-1][0] += t
        else: rs.append([t, italic(r)])
    data.append((u.note, rs))
json.dump(data, open(sys.argv[2], 'w', encoding='utf-8'), ensure_ascii=False)
with open(sys.argv[3], 'w', encoding='utf-8') as f:
    for n, rs in data:
        s = ''.join(('*' + t + '*') if it and t.strip() else t for t, it in rs).replace('\xa0', '~')
        if s.strip(): f.write(f'{n}\t{s}\n')
