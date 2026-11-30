"""Dump the body text of an unpacked DOCX with footnotes inlined as ⟦n: text⟧, for reading the whole translation.

usage: dump_text.py <unpacked-dir> <out.txt>
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from docxmodel import Model

sys.stdout.reconfigure(encoding='utf-8')
m = Model(sys.argv[1])
notes = {}
for u in m.units:
    if u.kind == 'note':
        notes.setdefault(u.note, []).append(u.key)
with open(sys.argv[2], 'w', encoding='utf-8') as f:
    for u in m.units:
        if u.kind != 'body' or not u.key.strip():
            continue
        t = u.key
        for off, num in reversed(u.refs):
            t = t[:off] + '⟦%d: %s⟧' % (num, ' ¶ '.join(notes.get(num, []))) + t[off:]
        f.write(t + '\n')
print('paragraphs', len(m.units), 'footnotes', len(m.fnum))
