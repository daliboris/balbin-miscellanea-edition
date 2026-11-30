"""Run-level model of a DOCX (body + footnotes) for locating text anchors.

Each unit is a w:p with a list of segments (run element or None, text). Footnote
reference runs contribute no text but are recorded so that note numbers and
original page numbers ([n] markers in the body) can be attached to matches.
"""
import re
from lxml import etree

W = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'
q = lambda t: f'{{{W}}}{t}'


def run_text(r):
    out = []
    for c in r:
        if c.tag == q('t'):
            out.append(c.text or '')
        elif c.tag == q('tab'):
            out.append('\t')
        elif c.tag in (q('br'), q('cr')):
            out.append('\n')
        elif c.tag == q('noBreakHyphen'):
            out.append('-')
    return ''.join(out)


class Unit:
    def __init__(self, kind, p, note=None):
        self.kind, self.p, self.note = kind, p, note
        self.segs = []          # (run, start, end)
        self.refs = []          # (offset, note_number)
        self.text = ''


class Model:
    def __init__(self, root_dir):
        parser = etree.XMLParser(huge_tree=True, remove_blank_text=False)
        self.doc = etree.parse(root_dir + '/word/document.xml', parser)
        self.fn = etree.parse(root_dir + '/word/footnotes.xml', parser)
        self.units = []
        self.fnum = {}            # footnote id -> displayed number
        n = 0
        body = self.doc.getroot().find(q('body'))
        for p in body.iter(q('p')):
            u = Unit('body', p)
            for r in p.iter(q('r')):
                if any(a.tag == q('del') for a in r.iterancestors()):
                    continue
                ref = r.find(q('footnoteReference'))
                if ref is not None:
                    n += 1
                    self.fnum[ref.get(q('id'))] = n
                    u.refs.append((len(u.text), n))
                    continue
                t = run_text(r)
                if t:
                    u.segs.append((r, len(u.text), len(u.text) + len(t)))
                    u.text += t
            self.units.append(u)
        # pages for body units: running [n] markers
        page = '?'
        self.note_page = {}
        for u in self.units:
            u.pages = []          # (offset, page)
            u.pages.append((0, page))
            for m in re.finditer(r'\[(\d+)\*?\]', u.text):
                page = m.group(1)
                u.pages.append((m.end(), page))
            for off, num in u.refs:
                self.note_page[num] = self.page_at(u, off)
        for f in self.fn.getroot().findall(q('footnote')):
            if f.get(q('type')):
                continue
            num = self.fnum.get(f.get(q('id')))
            for p in f.iter(q('p')):
                u = Unit('note', p, num)
                for r in p.iter(q('r')):
                    if any(a.tag == q('del') for a in r.iterancestors()):
                        continue
                    if r.find(q('footnoteRef')) is not None:
                        continue
                    t = run_text(r)
                    if t:
                        u.segs.append((r, len(u.text), len(u.text) + len(t)))
                        u.text += t
                u.pages = [(0, self.note_page.get(num, '?'))]
                self.units.append(u)
        for u in self.units:
            u.key = u.text.replace('\xa0', ' ').replace('\u2009', ' ')

    @staticmethod
    def page_at(u, off):
        pg = u.pages[0][1]
        for o, p in u.pages:
            if o <= off:
                pg = p
        return pg

    def last_note_before(self, u, off):
        """Number of the last footnote reference before offset (body), searching backwards."""
        idx = self.units.index(u)
        for o, num in reversed(u.refs):
            if o <= off:
                return num
        for v in reversed(self.units[:idx]):
            if v.kind == 'body' and v.refs:
                return v.refs[-1][1]
        return 0

    def find(self, anchor, scope=None, note=None):
        key = anchor.replace('\xa0', ' ')
        hits = []
        for u in self.units:
            if scope and u.kind != scope:
                continue
            if note is not None and u.note != note:
                continue
            start = 0
            while True:
                i = u.key.find(key, start)
                if i < 0:
                    break
                hits.append((u, i, i + len(key)))
                start = i + 1
        return hits
