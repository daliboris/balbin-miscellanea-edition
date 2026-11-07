# Gotchas

- **DOCX footnote numbers ≠ TEI note numbers.** Margin notes are typed as footnotes starting with `Marg.:`
  in the DOCX (325 of 1016 in `MM_II_00-19_po_korr_2026_1106.docx`), and the conversion splits some footnotes
  into a margin note and a footnote. When talking to the editors, use the DOCX numbers (as Word displays them).
  Cross-references inside notes ("srov. výše pozn. 87") use the numbering of older partial DOCX files and do not
  match the merged file.
- **Page numbers of the print** are typed in the DOCX text as `[n]`; the unnumbered front matter uses `[1*]`,
  `[2*]`, … Page `[114]` is missing in the current DOCX (`[113]` is followed by `[115]`), so the TEI lacks
  `pb n="114"` as well.
- **The TEI output has a duplicate `xml:id`** (`per.div-10.01.p-01.01`, the table of Charles IV's court).
  Parsers that collect IDs (lxml by default) reject the file; Python's `xml.etree` and Saxon do not mind.
- **Word does not allow comments inside footnotes** (COM: "comments can only be added to the main story";
  comment markers written into `footnotes.xml` are ignored). Review comments on a footnote must be anchored
  at its reference mark in the main text.
- **Do not put derived DOCX files into `text/input/docx` itself:** `balbin-conversion.xpl` selects input files
  by regular expressions such as `^.*00-19(_.)?[^%\s]*\.*`, which would also match e.g.
  `MM_II_00-19_…_revize.docx`. Review copies live in the subfolder `revision/`, which `p:directory-list`
  (default `max-depth` 1) does not read.
