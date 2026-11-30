"""Build bibliography rows (original with italics vs corrected markup from bib_spec.py, changes highlighted).

usage: bib_build.py <book-dir> <rich.json> <out bib_rows.json>
"""
import re, json, difflib, sys
sys.stdout.reconfigure(encoding='utf-8')
sys.path.insert(0, sys.argv[1])
from bib_spec import MANUAL
data = json.load(open(sys.argv[2], encoding='utf-8'))
paras = {}
for fn, rs in data:
    paras.setdefault(fn, []).append(rs)
norm = lambda s: s.replace('\xa0', ' ')
def plain(rs): return ''.join(t for t, _ in rs)
def chars(rs): return [(c, it) for t, it in rs for c in t]
def parse_markup(s):
    out = []; it = False
    for c in s:
        if c == '*': it = not it; continue
        out.append((c, it))
    return out
def key(c, it): return (c.replace('\xa0', ' '), False if c.isspace() else it)
def toks(seq):
    res = []; txt = ''.join(c for c, _ in seq)
    for m in re.finditer(r'\w+|\s+|[^\w\s]', txt):
        a0, b0 = m.start(), m.end()
        it = any(seq[k][1] for k in range(a0, b0)) if not m.group().isspace() else False
        res.append((m.group(), it, a0, b0))
    return res
def compress(seq):
    res = []
    for c, it, h in seq:
        if res and res[-1][1] == it and res[-1][2] == h: res[-1][0] += c
        else: res.append([c, it, h])
    return res
out, errors = [], []
for fn, orig, corr in MANUAL:
    hit = None
    for rs in paras.get(fn, []):
        k = norm(plain(rs)).find(norm(orig))
        if k >= 0: hit = chars(rs)[k:k + len(orig)]; break
    if hit is None: errors.append((fn, orig)); continue
    A = [key(c, it) for c, it in hit]
    if corr is None:
        out.append(dict(fn=fn, orig=compress([[c, it, False] for c, it in A]), corr=None)); continue
    B = [key(c, it) for c, it in parse_markup(corr)]
    if A == B:
        out.append(dict(fn=fn, orig=compress([[c, it, False] for c, it in A]), corr=None)); continue
    TA, TB = toks(A), toks(B)
    ho = [False] * len(A); hc = [False] * len(B)
    sm = difflib.SequenceMatcher(None, [(t, i) for t, i, _, _ in TA], [(t, i) for t, i, _, _ in TB], autojunk=False)
    for op, i1, i2, j1, j2 in sm.get_opcodes():
        if op == 'equal': continue
        for t in TA[i1:i2]:
            for k in range(t[2], t[3]): ho[k] = True
        for t in TB[j1:j2]:
            for k in range(t[2], t[3]): hc[k] = True
        if op == 'delete':
            for jj in (j1 - 1, j1):
                if 0 <= jj < len(TB):
                    for k in range(TB[jj][2], TB[jj][3]): hc[k] = True
    out.append(dict(fn=fn, orig=compress([[c, it, h] for (c, it), h in zip(A, ho)]),
                    corr=compress([[c, it, h] for (c, it), h in zip(B, hc)])))
json.dump(out, open(sys.argv[3], 'w', encoding='utf-8'), ensure_ascii=False)
print('rows', len(out), 'changed', sum(1 for r in out if r['corr']), 'errors', len(errors))
for e in errors: print('NOT FOUND', e)
