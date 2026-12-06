"""Compare texts: original vs annotated (must be equal) and dots (rejected == original, accepted differs only in periods).

Tracked changes already present in the original (editors' revisions) count as accepted in every mode; 'reject'
rejects only the changes made by the dots stage (author AUTH).
"""
import sys, re
from lxml import etree
sys.stdout.reconfigure(encoding='utf-8')
W = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'
q = lambda t: f'{{{W}}}{t}'
AUTH = 'Claude (kontrola)'
def text(d, mode):
    out = []
    for f in ('document.xml', 'footnotes.xml'):
        t = etree.parse(f'{d}/word/{f}')
        for p in t.iter(q('p')):
            s = ''
            for e in p.iter(q('t'), q('delText')):
                ins = next((a for a in e.iterancestors(q('ins'))), None)
                dl = next((a for a in e.iterancestors(q('del'))), None)
                own = lambda c: mode == 'reject' and c.get(q('author')) == AUTH
                if dl is not None and not own(dl): continue
                if ins is not None and own(ins): continue
                s += e.text or ''
            out.append(s)
    return out
orig, annot, dots = sys.argv[1:4]
o = text(orig, 'accept')
print('annotated text unchanged:', o == text(annot, 'accept'))
print('dots rejected == original:', o == text(dots, 'reject'))
a = text(dots, 'accept')
diff = [(x, y) for x, y in zip(o, a) if x != y]
ok = all(x.replace('.', '') == y.replace('.', '') for x, y in diff) and len(o) == len(a)
print('dots accepted differs only in periods:', ok, 'changed paragraphs', len(diff))
