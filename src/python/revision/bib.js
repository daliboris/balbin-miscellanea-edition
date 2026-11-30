// Builds the table of cited literature from bib_rows.json and the book description book.json.
// usage: node bib.js <book-dir> <bib_rows.json> <out.docx>
const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell, WidthType, ShadingType,
  HeadingLevel, AlignmentType, PageOrientation, LevelFormat, BorderStyle,
} = require('docx');

const book = JSON.parse(fs.readFileSync(path.join(process.argv[2], 'book.json'), 'utf8'));
const rows = JSON.parse(fs.readFileSync(process.argv[3], 'utf8'));
const FONT = 'Cambria';
const border = { style: BorderStyle.SINGLE, size: 4, color: 'A6A6A6' };
const borders = { top: border, bottom: border, left: border, right: border };

function runs(text, opts = {}) {   // mini markup: **x** = bold + yellow, _x_ = italic
  const out = []; const re = /(\*\*[^*]+\*\*|_[^_]+_)/g; let last = 0, m;
  while ((m = re.exec(text))) {
    if (m.index > last) out.push(new TextRun({ text: text.slice(last, m.index), ...opts }));
    const t = m[0];
    if (t.startsWith('**')) out.push(new TextRun({ text: t.slice(2, -2), bold: true, highlight: 'yellow', ...opts }));
    else out.push(new TextRun({ text: t.slice(1, -1), italics: true, ...opts }));
    last = m.index + t.length;
  }
  if (last < text.length) out.push(new TextRun({ text: text.slice(last), ...opts }));
  return out;
}
const P = (t) => new Paragraph({ children: runs(t), spacing: { after: 100 } });
const H1 = (t) => new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun(t)] });
const B = (t) => new Paragraph({ numbering: { reference: 'bullets', level: 0 }, children: runs(t), spacing: { after: 60 } });
function cell(content, w, head = false) {
  const children = Array.isArray(content) ? content : [new Paragraph({ children: runs(String(content), head ? { bold: true } : {}) })];
  return new TableCell({ borders, width: { size: w, type: WidthType.DXA },
    shading: head ? { fill: 'E7E6E6', type: ShadingType.CLEAR, color: 'auto' } : undefined,
    margins: { top: 50, bottom: 50, left: 90, right: 90 }, children });
}
const rich = seq => [new Paragraph({ children: seq.map(([t, it, h]) => new TextRun({ text: t, italics: it, highlight: h ? 'yellow' : undefined })) })];
const W = [1000, 6785, 6785];
const trs = rows.map(r => new TableRow({ cantSplit: true, children: [
  cell(String(r.fn), W[0]), cell(rich(r.orig), W[1]), cell(r.corr ? rich(r.corr) : [new Paragraph('')], W[2])] }));
const changed = rows.filter(r => r.corr).length;

const doc = new Document({
  styles: {
    default: { document: { run: { font: FONT, size: 20 } } },
    paragraphStyles: [
      { id: 'Title', name: 'Title', basedOn: 'Normal', run: { font: FONT, size: 34, bold: true }, paragraph: { spacing: { before: 0, after: 120 }, keepNext: true } },
      { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true, run: { font: FONT, size: 28, bold: true }, paragraph: { spacing: { before: 300, after: 120 }, keepNext: true, outlineLevel: 0 } },
    ],
  },
  numbering: { config: [{ reference: 'bullets', levels: [{ level: 0, format: LevelFormat.BULLET, text: '•', alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 540, hanging: 270 } } } }] }] },
  sections: [{
    properties: { page: { size: { width: 11906, height: 16838, orientation: PageOrientation.LANDSCAPE }, margin: { top: 1000, bottom: 1000, left: 1134, right: 1134 } } },
    children: [
      new Paragraph({ style: 'Title', children: [new TextRun('Citovaná literatura v poznámkách pod čarou')] }),
      P(`${book.title_markup}. Zdroj: ${book.source} (čísla poznámek podle této verze) · stav k ${book.date} · automaticky asistovaná kontrola (Claude).`),
      H1('Jak tabulku číst'),
      B('Sloupec 1: číslo poznámky pod čarou. Sloupec 2: bibliografický údaj tak, jak je v dokumentu (včetně kurzívy). Sloupec 3: navržené sjednocené znění; prázdný, pokud úprava není potřeba.'),
      B('Žlutě ve sloupci 3: nový nebo změněný text, případně změna řezu písma (kurzíva ↔ antikva). Žlutě podbarvená mezera nebo sousední slovo ve sloupci 3 označuje místo, odkud bylo něco jen odstraněno (např. čárka nebo tečka).'),
      B('Žlutě ve sloupci 2: část původního znění, která se mění nebo odpadá.'),
      B('U „Cit.:“ je uvedena jen rozepsaná část za rovnítkem; Balbínova zkratka před rovnítkem se neupravuje. U ostatních poznámek je vyňat jen bibliografický údaj, okolní věta zůstává beze změny.'),
      B(`Celkem ${rows.length} bibliografických údajů, z toho ${changed} s navrženou úpravou.`),
      H1('Zásady sjednocení'),
      P(book.bib.principles_intro),
      B('Pořadí a oddělovače: Autor, _Titul_, díl, místo rok, s. … – části oddělují čárky, mezi místem a rokem vydání čárka není (Praha 2002). Za titulem nestojí tečka.'),
      B('Jméno autora v přirozeném pořadí (Jindřich Benatzky, ne „Benatzky, Jindřich“); iniciály v úplných citacích rozepsány (Athanasius Kircher, Václav Vladivoj Tomek). Překladatel za titulem: _Titul_, přel. Jméno Příjmení, místo rok.'),
      B('Antičtí autoři: latinští v ustálené latinské podobě (Horatius, Ovidius, Propertius, Seneca), řečtí v české podobě (Plútarchos, Díogenés Laertios, Strabón); místo v díle arabskými číslicemi oddělenými čárkou, bez „kap.“ a „verš“ (Horatius, _Carmina_, 4, 12, 28).'),
      B('Kurzíva: název knihy nebo článku. Kurzívou se nesazí číslo dílu, stránkový údaj, interpunkce za titulem ani název časopisu či sborníku (Těšínsko, Heraldická ročenka).'),
      B('Díly: římské číslo dílu přímo za titulem bez čárky (_Opera omnia_ XII, _Dějepis města Prahy_ I, _Moralia_ II); počet svazků jako rozsah (I–III).'),
      B('Balbínova _Miscellanea_ ve tvaru dekáda/kniha (_Miscellanea_ I/X, II/I); Bible jako _Bible_, kniha kapitola, verš (bez „Starý zákon“).'),
      ...book.bib.extra.map(B),
      new Paragraph({ children: [] }),
      new Table({ width: { size: W.reduce((a, b) => a + b, 0), type: WidthType.DXA }, columnWidths: W,
        rows: [new TableRow({ tableHeader: true, children: ['Pozn.', 'Původní znění v dokumentu', 'Upravené znění'].map((h, i) => cell(h, W[i], true)) }), ...trs] }),
    ],
  }],
});
Packer.toBuffer(doc).then(b => { fs.writeFileSync(process.argv[4], b); console.log('ok', b.length); });
