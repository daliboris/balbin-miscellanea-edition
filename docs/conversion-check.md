# DOCX → TEI conversion check

`src/python/compare_docx_tei.py` compares the wording of a translation DOCX with the TEI produced from it by
`balbin-conversion.xpl` (`bcl:translation-xml-to-tei`). It is a regression test of the conversion: any word
added, lost or changed on the way from Word to TEI is reported, with a location that editors can find in Word.

Only the Python standard library is needed (tested with Python 3.14).

## Running

From any directory (PowerShell; the examples run from the repository folder):

```powershell
src/scripts/check-conversion.ps1
src/scripts/check-conversion.ps1 -Docx <file.docx> -Tei <file.xml> -Output <report.md> -Whitespace
```

Git Bash / Linux: `src/scripts/check-conversion.sh [docx] [tei] [output] [--whitespace]`. Relative paths are
relative to the current directory; `-Help` / `--help` shows all parameters.

Defaults: `local/edition/text/input/docx/MM_II_00-19_po_korr_2026_1106.docx` and
`local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml` next to this repository, report
`_/debug/conversion-check.md` in the repository (git-ignored). Exit code 0 = no text differences, 1 = differences found.

## What is compared

- **Main text**, word by word: DOCX body paragraphs vs. TEI `p`, `head`, `titlePart`, `quote` and `cit/bibl`
  outside notes. Ignored: page markers `[n]`, footnote references, `pb`, Word comments (`app`). `supplied` is
  rendered in square brackets, as typed in the DOCX; `lb` and `w:br` as `/`.
- **Notes**, paragraph by paragraph: DOCX footnote paragraphs (including `Marg.:` margin notes) vs. TEI `note/p`
  and `note[@place='margin']` (prefixed `Marg.: `). Notes are aligned as sequences, so a lost or split note
  shows up as "only in DOCX" / "only in TEI".
- Whitespace-only differences in notes (no-break space → space, doubled spaces) are counted; `--whitespace`
  lists them.
- Tracked changes: inserted text counts, deleted text (`w:del`) does not – the accepted view.

## Locations in the report

- `page` – the last `[n]` marker before the place in the DOCX (`[1*]` etc. for the unnumbered front matter);
- `after note` / `note` – DOCX footnote number, counted in the order of references as Word displays it. Margin
  notes are footnotes in the DOCX, so the numbers differ from the numbering of TEI notes.

## Known differences (state 2026-11-07, `MM_II_00-19_po_korr_2026_1106.docx`)

1. The front matter before chapter I (title paragraph, motto, dedication to Adolf Vratislav ze Šternberka,
   pages `[1*]`–`[3*]`) is missing in the TEI.
2. Hyperlinks in footnotes are dropped (20 notes); what remains looks like truncated notes ("online:",
   "(; Okolski", a dash at the end) and causes doubled spaces.
3. The footnote with Mameranus (DOCX note 404) has its text three times in the TEI.
4. DOCX note 483 ("Následující český text je transliterován.") is missing; two margin notes in one footnote
   ("Lupáč.", "Veleslavín.") are merged without a space.
5. Line breaks (`w:br`) in verse quotations end up in the wrong place ("končin,za", "přátele,také").
6. Spaces next to the boundaries of Word comments are lost ("zejménati", "(provinciarum)a").
7. No-break spaces are replaced by ordinary spaces.
