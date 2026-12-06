# Editors' review of the translation (proofreading)

Tools for reviewing a translation DOCX before it is converted: a full reading of the text yields findings
(spelling, grammar, typography, consistency of the notes, factual doubts), which are turned into documents for the
editors. The text of the translation itself is never changed: the outputs are copies with Word comments or tracked
changes, and separate overview documents. Used for Liber I, chapters 00–19 (November 2026, outputs in
`revision/MM_II/`), Liber II, parts I–IV (`revision/MISC_II_2/`, 2026-11-30) and *Animadversiones ad clypeos*
(book `animadversiones`, `revision/Animadversiones/`, 2026-12-06).

## Outputs

All go to `../local/edition/text/input/docx/revision/<name>/` (`name` from `book.json`); the subfolder is not read
by the conversion (see `docs/gotchas.md`).

| File | Content |
|---|---|
| `<source>_revize.docx` | copy of the translation with one comment per finding, author „Claude (kontrola)“; text unchanged |
| `<name>_prehled_revize.docx` | overview: summary, systemic inconsistencies, places to verify, findings by part, yellow highlights, footnote dot changes |
| `<source>_tecky.docx` | copy with footnote periods as tracked changes (round 2 rules, below) |
| `<name>_citovana_literatura.docx` | table: footnote – bibliographic entry as in the DOCX – unified form, changes highlighted yellow |

Word does not allow comments inside footnotes: findings in a footnote are anchored at its reference mark in the
main text and the comment starts with „Pozn. n, úsek „…“:“.

## Workflow for a new book

The scripts run from any directory (the examples from the repository folder); relative paths are relative to the
current directory, `-Help` / `--help` shows all parameters.

1. `src/scripts/revision.ps1 -Stage setup` once (Python venv with `lxml` in `_/revision-venv`, Node package `docx` in
   `src/python/revision/node_modules`; needs Python 3 and Node.js).
2. Create `src/python/revision/books/<book>/` with `book.json` (copy `misc-ii-2` and adapt it). The book data
   contain the findings, which are internal to the editors: `books/` is git-ignored and must not be committed.
3. `src/scripts/revision.ps1 -Docx <file.docx> -Book <book> -Stage text` writes `_/revision/<book>/docx_text.txt` (body text
   with footnotes inlined as `⟦n: …⟧`, page markers `[n]`) and `notes_markup.txt` (footnotes with italics as
   `*…*`).
4. Read the whole text and write `findings.py`: a list `F` of `(category, anchor, issue, fix[, dict(occ=N)])`.
   The anchor is a verbatim piece of the DOCX text that must occur exactly once (otherwise give `occ`, the index of
   the occurrence); categories are in `CATS`. Write `bib_spec.py`: `MANUAL` = `(footnote, original text, corrected
   markup with *italics* or None)`. Fill in the systemic sections of `book.json` (counts of variants etc.).
5. `src/scripts/revision.ps1 -Docx <file.docx> -Book <book> -Stage all` (= `dots review bib verify`). Existing outputs are
   not overwritten without `-Force`.
6. Check the outputs in Word; `verify` reports whether the copies keep the text of the translation.

Bash: `src/scripts/revision.sh -d <file.docx> -b <book> [-o dir] [-w dir] [-f] text all`.

### `book.json`

- `name`, `source`, `date`, `title`, `title_markup` – names of the outputs and headings.
- `parts_start`, `parts` – how the findings are grouped: a body paragraph matching a regular expression starts the
  named part.
- `dots_exclude` – footnotes the dot rules must leave alone (number → reason shown in the overview).
- `report` – text of chapter 2 of the overview (names table, titles, labels table, apparatus, typography,
  structure); `{marg}` = number of margin notes, `{bib_file}` = name of the literature table.
- `bib` – introduction and book-specific bullets of the principles in the literature table.

## Rules

- Prepositions with or without vowel (v/ve, z/ze, k/ke) are not checked (editors' decision, November 2026).
- Footnote periods (round 2): a segment runs from a label (`Pozn.`, `Cit.`, `Marg.`, also in the middle of a
  paragraph) to the next one. `Pozn.`/`Cit.` segments get a final period unless they end with other punctuation;
  `Marg.` segments lose the final period. A period that belongs to an ordinal or an abbreviation is kept
  („Marg.: VII. Jindřich III.“), and so are footnotes without a label; both are listed in the overview.
- Bibliography: Author, *Title*, volume, place year, pages; author in natural order; Latin authors in Latin form,
  Greek authors in Czech form; places in ancient works in Arabic numerals; italics only for titles; Balbín's
  *Miscellanea* as decade/book (I/X). The principles are printed in the table itself (`bib.js`).

## Scripts (`src/python/revision/`)

| Script | Purpose |
|---|---|
| `docx_zip.py` | unpack / pack a DOCX (keeps the order of the original archive) |
| `docxmodel.py` | run-level model of body and footnotes: displayed note numbers, page markers, text search |
| `dump_text.py`, `rich_notes.py` | text for reading; footnotes with italics |
| `annotate.py` | comments from `findings.py` into a copy; finding locations as JSON |
| `prep_report.py`, `report.js` | data and DOCX of the overview |
| `dots.py` | footnote periods as tracked changes |
| `bib_build.py`, `bib.js` | literature table |
| `verify_texts.py` | the commented copy has the same text; the dots copy equals the original when its own changes are rejected and differs only in periods when they are accepted (tracked changes already in the original count as accepted) |

Intermediate files are in `_/revision/<book>/` (git-ignored).
