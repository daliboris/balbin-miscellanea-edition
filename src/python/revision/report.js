// Builds the editors' review report (variant A) from report.json and the book description book.json.
// usage: node report.js <book-dir> <report.json> <out.docx>
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell, WidthType, ShadingType,
  HeadingLevel, AlignmentType, PageOrientation, LevelFormat, BorderStyle, Footer, PageNumber,
} = require('docx');

const book = JSON.parse(fs.readFileSync(path.join(process.argv[2], 'book.json'), 'utf8'));
const data = JSON.parse(fs.readFileSync(process.argv[3], 'utf8'));
const R = book.report;
const SRC = book.source;
const BASE = SRC.replace(/\.docx$/i, '');
const BIB = `${book.name}_citovana_literatura.docx`;
const fill = t => t.replace('{marg}', String(data.stats.marg)).replace('{bib_file}', BIB);
const FONT = 'Calibri';
const border = { style: BorderStyle.SINGLE, size: 4, color: 'BFBFBF' };
const borders = { top: border, bottom: border, left: border, right: border };
const HEAD = 'DCE6F1';

const p = (text, opts = {}) => new Paragraph({ children: [new TextRun({ text, ...opts.run })], ...opts.par });
const h1 = t => new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun(t)] });
const h2 = t => new Paragraph({ heading: HeadingLevel.HEADING_2, children: [new TextRun(t)] });
const h3 = t => new Paragraph({ heading: HeadingLevel.HEADING_3, children: [new TextRun(t)] });
const bullet = (arr) => new Paragraph({ numbering: { reference: 'bul', level: 0 },
  children: (Array.isArray(arr) ? arr : [arr]).map(a => new TextRun(a)) });

function cell(children, width, header = false) {
  const kids = (Array.isArray(children) ? children : [children]).map(c =>
    c instanceof Paragraph ? c : new Paragraph({ children: [new TextRun({ text: String(c), bold: header, size: 18 })] }));
  return new TableCell({
    borders, width: { size: width, type: WidthType.DXA },
    shading: header ? { fill: HEAD, type: ShadingType.CLEAR, color: 'auto' } : undefined,
    margins: { top: 60, bottom: 60, left: 100, right: 100 },
    children: kids,
  });
}
function table(widths, header, rows) {
  const total = widths.reduce((a, b) => a + b, 0);
  return new Table({
    width: { size: total, type: WidthType.DXA }, columnWidths: widths,
    rows: [
      new TableRow({ tableHeader: true, children: header.map((h, i) => cell(h, widths[i], true)) }),
      ...rows.map(r => new TableRow({ cantSplit: true, children: r.map((c, i) => cell(c, widths[i])) })),
    ],
  });
}
const small = (text, extra = {}) => new TextRun({ text, size: 18, ...extra });
const place = f => {
  const lines = [new Paragraph({ children: [small(`s. [${f.page}]`, { bold: true })] })];
  if (f.kind === 'note') lines.push(new Paragraph({ children: [small(`pozn. ${f.note}`)] }));
  else if (f.near) lines.push(new Paragraph({ children: [small(`text, za pozn. ${f.near}`, { color: '595959' })] }));
  else lines.push(new Paragraph({ children: [small('text', { color: '595959' })] }));
  return lines;
};
const ctx = f => {
  const [a, b, c] = f.ctx;
  const cut = s => s.replace(/\s+/g, ' ');
  return new Paragraph({ children: [
    small('…' + cut(a).slice(-60), { color: '595959' }),
    small(cut(b), { bold: true, highlight: 'yellow' }),
    small(cut(c).slice(0, 60) + '…', { color: '595959' }),
  ] });
};

const st = data.stats;
const F = data.findings;
const byCat = {};
F.forEach(f => { byCat[f.catname] = (byCat[f.catname] || 0) + 1; });
const children = [];

children.push(new Paragraph({ heading: HeadingLevel.TITLE, children: [new TextRun('Revize překladu – přehled problematických míst')] }));
children.push(p(book.title, { run: { size: 26 } }));
children.push(p(`Zdroj: ${SRC} · stav k ${book.date} · automaticky asistovaná kontrola (Claude)`, { run: { color: '595959' } }));

children.push(h1('Jak s dokumentem pracovat'));
children.push(bullet([{ text: 'Místo: ', bold: true }, `${R.page_note} „pozn. n“ je číslo poznámky pod čarou v DOCX; marginálie „Marg.“ se počítají také. U hlavního textu je uvedena poslední poznámka před daným místem („za pozn. n“).`]));
children.push(bullet([{ text: 'Úryvek ', bold: true }, 'ukazuje kontext; problematický úsek je tučně a žlutě podbarven.']));
children.push(bullet([{ text: 'Komentáře v DOCX: ', bold: true }, `všechna konkrétní místa z kapitoly 4 jsou zároveň vložena jako komentáře autora „Claude (kontrola)“ do kopie překladu ${BASE}_revize.docx. Text překladu v kopii není změněn. Word neumožňuje komentáře uvnitř poznámek pod čarou, proto jsou nálezy v poznámkách připojeny k číslu poznámky v hlavním textu; komentář začíná „Pozn. n, úsek „…“:“.`]));
children.push(bullet([{ text: 'Systémové nejednotnosti ', bold: true }, '(kapitola 2) nejsou v komentářích rozepsány u každého výskytu. Je třeba se dohodnout na řešení a pak je sjednotit hromadně.']));
children.push(bullet([{ text: 'Kategorie „Věcná chyba / k ověření“ ', bold: true }, 'obsahuje místa, kde jde o domněnku nebo kde je třeba nahlédnout do latinského originálu. Nejsou to jisté chyby.']));
children.push(bullet([{ text: 'Vokalizace předložek ', bold: true }, '(v/ve, z/ze, k/ke) se podle dřívější dohody nekontrolovala.']));

children.push(h1('1. Souhrn'));
children.push(table([5000, 1500], ['Kategorie', 'Počet míst'],
  Object.entries(byCat).sort((a, b) => b[1] - a[1]).map(([k, v]) => [k, String(v)]).concat([['Celkem', String(F.length)]])));
children.push(p(''));
children.push(bullet(`Dokument obsahuje ${st.notes} poznámek pod čarou, z toho ${st.marg} marginálií („Marg.“).`));
children.push(bullet(st.ins + st.dels
  ? `V dokumentu je ${st.comments} komentářů redakčního týmu a nepřijaté revize (${st.ins}× vložení, ${st.dels}× odstranění). Před dalším zpracováním je třeba je vyřešit.`
  : `V dokumentu je ${st.comments} komentářů redakčního týmu; nepřijaté revize v něm nejsou. Komentáře je třeba před dalším zpracováním vyřešit.`));
children.push(bullet(`${data.yellow.length} úseků je zvýrazněno žlutě (varianty překladu, otazníky, latinské vsuvky, pracovní poznámky); přehled je v kapitole 5.`));
(R.summary_extra || []).forEach(t => children.push(bullet(fill(t))));
children.push(bullet(`Související dokumenty: tečky v poznámkách jako sledované změny (kapitola 6) a tabulka citované literatury ${BIB}.`));

children.push(h1('2. Systémové nejednotnosti a doporučení'));
children.push(h2('2.1 Podoby jmen a názvů'));
children.push(p(R.names_intro));
children.push(table([6000, 2200, 6638], ['Varianty', 'Výskyt', 'Doporučení'], R.names));
children.push(h2('2.2 Tituly a oslovení'));
R.titles.forEach(t => children.push(bullet(fill(t))));
children.push(h2('2.3 Poznámkový aparát'));
children.push(h3('Návěští poznámek'));
children.push(table([4500, 1500, 8838], ['Návěští', 'Počet', 'Poznámka'], R.labels.map(r => r.map(fill))));
children.push(p(''));
R.apparatus.forEach(t => children.push(bullet(fill(t))));
children.push(h2('2.4 Typografie'));
R.typography.forEach(t => children.push(bullet(fill(t))));
children.push(h2('2.5 Nedokončený text a struktura'));
R.structure.forEach(t => children.push(bullet(fill(t))));

// ---------- 3 verification subset
children.push(h1('3. Místa k ověření (věcné chyby a sporná místa)'));
children.push(p('Výběr z kapitoly 4: místa, kde je pravděpodobná věcná chyba nebo je třeba nahlédnout do originálu.'));
children.push(table([1500, 5600, 4600, 3138], ['Místo', 'Úryvek', 'Problém', 'Návrh'],
  F.filter(f => f.cat === 'V').map(f => [place(f), ctx(f), f.issue, f.fix || '–'])));

// ---------- 4 by part
children.push(h1('4. Nálezy podle částí'));
const CW = [1400, 1700, 5200, 3900, 2638];
for (const ch of data.chapters) {
  const rows = F.filter(f => f.chapter === ch);
  if (!rows.length) continue;
  children.push(h2(`${ch} (${rows.length})`));
  children.push(table(CW, ['Místo', 'Kategorie', 'Úryvek', 'Problém', 'Návrh'],
    rows.map(f => [place(f), f.catname, ctx(f), f.issue, f.fix || '–'])));
}

// ---------- 5 yellow
children.push(h1('5. Nedokončená místa (žlutě zvýrazněno v DOCX)'));
children.push(p('Úseky, které jsou v DOCX zvýrazněny žlutě: varianty překladu, otázky překladatelů, latinské vsuvky a pracovní poznámky čekající na rozhodnutí.'));
children.push(table([1500, 3200, 10138], ['Místo', 'Část', 'Zvýrazněný text'],
  data.yellow.map(y => [place({ page: y.page, kind: y.note ? 'note' : 'body', note: y.note, near: y.near }), y.chapter,
    y.text.length > 400 ? y.text.slice(0, 400) + '…' : y.text])));

// ---------- 6 dots
const D = data.dots;
if (D) {
children.push(h1('6. Tečky v poznámkách (sledované změny)'));
children.push(p(`Podle pravidel z redakce Liber I jsou v kopii ${BASE}_tecky.docx vloženy sledované změny autora „Claude (kontrola)“. Dají se přijmout hromadně nebo jednotlivě; jiné změny kopie neobsahuje.`));
children.push(bullet(`Za úseky „Marg.“ odstraněna koncová tečka: ${D.marg}×.`));
children.push(bullet(`Za úseky „Cit.“ doplněna tečka: ${D.cit}×; za úseky „Pozn.“: ${D.pozn}× (většinou za internetovou adresou).`));
children.push(bullet(`Tečka ponechána, protože patří k řadové číslovce (${D.kept.length}×): marginálie „I.“ až „IV.“ v předmluvě a pořadová čísla s panovnickými čísly v řadách maršálků a číšníků („VII. Jindřich III.“, „XVII.“). Rozhodněte, zda u nich tečku ponechat.`));
children.push(table([1200, 4500, 9138], ['Pozn.', 'Důvod', 'Úsek'],
  D.skipped.map(x => [x[0], x[1].replace('NEUPRAVENO – ', 'neupraveno: '), x[2]])));
}

const doc = new Document({
  creator: 'Claude', title: 'Revize překladu – přehled problematických míst',
  styles: {
    default: { document: { run: { font: FONT, size: 20 } } },
    paragraphStyles: [
      { id: 'Title', name: 'Title', basedOn: 'Normal', run: { font: FONT, size: 40, bold: true, color: '1F3864' }, paragraph: { spacing: { before: 0, after: 120 }, keepNext: true } },
      { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true, run: { font: FONT, size: 30, bold: true, color: '1F3864' }, paragraph: { spacing: { before: 360, after: 120 }, keepNext: true, outlineLevel: 0 } },
      { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true, run: { font: FONT, size: 24, bold: true, color: '2E5395' }, paragraph: { spacing: { before: 240, after: 100 }, keepNext: true, outlineLevel: 1 } },
      { id: 'Heading3', name: 'Heading 3', basedOn: 'Normal', next: 'Normal', quickFormat: true, run: { font: FONT, size: 21, bold: true }, paragraph: { spacing: { before: 160, after: 80 }, keepNext: true, outlineLevel: 2 } },
    ],
  },
  numbering: { config: [{ reference: 'bul', levels: [{ level: 0, format: LevelFormat.BULLET, text: '•', alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 400, hanging: 260 } } } }] }] },
  sections: [{
    properties: { page: { size: { width: 11906, height: 16838, orientation: PageOrientation.LANDSCAPE }, margin: { top: 1000, bottom: 1000, left: 1000, right: 1000 } } },
    footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.RIGHT, children: [new TextRun({ children: ['Strana ', PageNumber.CURRENT, ' z ', PageNumber.TOTAL_PAGES], size: 16, color: '808080' })] })] }) },
    children,
  }],
});
Packer.toBuffer(doc).then(b => { fs.writeFileSync(process.argv[4], b); console.log('ok', b.length); });
