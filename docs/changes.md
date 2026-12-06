# Changes

## 2026-12-06 – Editors' review of Animadversiones ad clypeos

- **Request:** run the editors' review (`docs/revision.md`) on
  `Balbin_Animadversiones-ad-clypeos_2026_1130_vecer.docx`.
- **What:** book data in `src/python/revision/books/animadversiones/` (findings, bibliography, overview texts;
  internal, not in the repository); outputs in `revision/Animadversiones/`. `src/python/revision/books/` is now
  git-ignored and the data of `misc-ii-2` were removed from the commit that introduced the scripts (not yet pushed).
  `verify_texts.py` now rejects only the changes of the dots stage, and the dots chapter of the overview
  (`report.js`) no longer contains text specific to Liber II.
- **Why:** the DOCX contains unaccepted tracked changes of the editors, so the old check (reject all changes)
  reported a false difference; the overview printed Liber II margin-note examples for every book.

## 2026-11-30 – Scripts for the editors' review of the translation

- **Request:** apply the proofreading procedure used for `MM_II_00-19_po_korr_2026_1106_BL.docx` to
  `MISC_II_2_pars I-IV_upr_MH_2026_1128_new_clean.docx`, then keep the scripts and describe them.
- **What:** new folder `src/python/revision/` (Python scripts with `lxml`, DOCX generators in Node.js with `docx`),
  book data in `src/python/revision/books/misc-ii-2/` (`book.json`, `findings.py`, `bib_spec.py`; internal,
  git-ignored), launchers `src/run/revision.{ps1,sh}` with stages `setup text dots review bib verify`, description in `docs/revision.md`;
  `.gitignore` ignores `src/python/revision/node_modules/` and `__pycache__/`.
- **Why:** the scripts of the first two review rounds (Liber I, November 2026) lived only in session scratch
  directories and were lost; they had to be recovered from session transcripts. Book-specific content (findings,
  bibliography, texts of the overview, grouping into parts, excluded footnotes) is now separated from the code.
- **Change against the earlier procedure:** the footnote dot rule no longer removes a period that belongs to an
  ordinal or an abbreviation (17 margin notes in MISC II/2, e.g. „VII. Jindřich III.“).
- **Result:** the launchers reproduce the outputs delivered to `revision/MISC_II_2/` (252 comments, 63 tracked
  changes, 86 bibliographic entries); the conversion pipelines are unchanged.

## 2026-11-29 – Embedding the registers into the TEI text

- **Request:** add a step that copies the entities generated from OpenRefine (`<tei:listPerson>` etc.) into the
  `standOff` of the TEI document with the text, as a new document with the suffix `.full.xml`.
- **What:** new stage `embed` (step `bne:embed-registers`) in `src/run/balbin-openrefine-to-tei.xpl`, run after
  `convert` and before `merge`; new stylesheet `src/xslt/wikidata/tei-embed-registers.xsl`; the launchers
  `openrefine-to-tei.{ps1,sh}` accept the stage. The texts are the results of the transfers
  (`bne:transfer/@result` in `src/data/wikidata-insertion.xml`, now
  `text/wikidata/tei/miscellanea-decas-ii-liber-i-00-19.xml`); the lists of `persons.xml`, `places.xml`,
  `noble-houses.xml` and `organizations.xml` are appended to the existing `standOff` or a new `standOff` is put
  before `text`. Elements are rebuilt in the TEI namespace without the prefix `tei:` and the stray namespace
  declarations of the register files.
- **Behaviour change:** a bare run of the pipeline now also runs `embed` (default `stages` is
  `download convert embed merge`).
- **Result:** `…-00-19.full.xml` has 4 lists with 2693 entities; its `text` is identical to the source.
  Duplicate `@xml:id`s are only reported (see `docs/gotchas.md`).

## 2026-11-29 – Running `balbin-openrefine-to-tei.xpl` from a script

- **Request:** make the pipeline runnable by a script instead of editing `p:use-when` on its top-level calls.
- **What:** new options `stages` (space-separated `download convert merge`, default all; always run in this
  order, `convert` waits for `download`; an unknown stage raises `bne:unknown-stage` before anything runs),
  `configuration` (default `../data/wikidata-insertion.xml`) and `force-conversion` (default true, as before);
  new launchers `src/run/openrefine-to-tei.ps1` / `.sh` (`-Stages`, `-Cached`, `-DebugOutput`). The result port
  lists the outputs of each stage run (`c:result/@stage`).
- **Behaviour changes:** a bare run of the pipeline now runs all three stages (before: only `merge` was
  enabled); `debug-path` defaults to empty (before: always `../../_/debug/openrefine-to-tei`).
- **Checked:** `convert merge` into a temporary directory builds the registers with the local entities, the
  merged export is byte-identical to the current one; an unknown stage stops the run without writing output.
  `download` was not run (it only downloads records not yet stored).

## 2026-11-29 – Register entries and keys for entities without a Wikidata record

- **Request:** rows of the OpenRefine exports without a WikidataID were dropped; they should also get a TEI
  record with a generated identifier, referenced from `tei:persName`, `tei:orgName` and `tei:placeName` in the
  edition.
- **What:** rows without a WikidataID get a local key `balbin-<type>-<slug>` (types `person`, `noble-house`,
  `place`, `organization`; slug from the column `Wikidata`). New stylesheets
  `open-refine-assign-local-keys.xsl` and `local-entities-to-tei.xsl`, new steps
  `bne:collect-open-refine-items` (all ranges of `src/data/wikidata-insertion.xml` → rows with keys) and
  `bne:make-local-entities` in `src/xproc/balbin-wikidata.xpl`. `open-refine-json-to-items.xsl` now also
  outputs the entity type, the name and the supplementary columns. `bne:insert-wikidata-to-edition` takes the
  rows on a new port `items` (option `range`) instead of listing the exports itself; `balbin-insert-wikidata.xpl`
  stores the table as `text/wikidata/reports/open-refine-items.xml`. `bne:convert-wikidata-to-tei` has a new
  option `configuration` and adds the local entities to the registers. Old `balbin-` keys are replaced like
  `wikidata-` keys (also in `tei-insert-keys-from-maps.xsl`).
- **Grouping (decided by the user):** rows with the same type, name and identical, not all empty supplementary
  columns (VIAF, NK ČR AUT, CAM, Další autority, Literatura, Poznámka, Popis, Rejstřík, Anotace, Identifikátor)
  share one key; all other rows get their own key. A filled column `Identifikátor` (planned for a later
  stage in OpenRefine) decides alone. Keys are assigned over all ranges at once, so the edition and the
  registers agree.
- **Register entry:** name `type="main"` from `Wikidata`, `type="sort"` from `Rejstřík` or the name; notes from
  Popis, Poznámka, Anotace, Literatura and Další autority (when it holds more than links); `ptr` from VIAF,
  NK ČR AUT, CAM and the URLs in Další autority.
- **Result** (test run 2026-11-29 into a temporary directory, outputs in `local/edition` not regenerated): 1291
  rows → 1252 local keys (person 1025, noble-house 163, organization 45, place 19); all rows matched (00-07: 304
  local keys inserted, 08-15: 605, 16-19: 317, 17-19: 65), the Wikidata keys unchanged; every local key in the
  text has a register entry; the transfer to 00–19 carries 1230 local keys besides the 3298 Wikidata keys.

## 2026-11-29 – Transferring Wikidata keys into chapters 00–19

- **Request:** carry the keys of the range files (00-07, 08-15, 16-19, 17-19) into the merged file 00–19,
  whose entity IDs differ (chapters renumbered, paragraphs merged, entities reordered), via a conversion table
  between old and new IDs.
- **What:** new steps `bne:map-entity-ids` (`tei-map-entity-ids.xsl`) and `bne:insert-keys-from-maps`
  (`tei-insert-keys-from-maps.xsl`) in `src/xproc/balbin-wikidata.xpl`; new run pipeline
  `src/run/balbin-transfer-wikidata.xpl` (launchers `transfer-wikidata.ps1` / `.sh`); `bne:transfer` and
  `maps-directory` in `src/data/wikidata-insertion.xml`. Outputs: `text/wikidata/maps/<source>-to-00-19.xml`,
  `text/wikidata/tei/…-00-19.xml`, `text/wikidata/reports/00-19.report.xml`.
- **How:** chapters by the Roman numeral in `head`; blocks (children of `div`) aligned by their first words or by
  word similarity; entities by identical text (k-th to k-th), identical text in a neighbouring block, similar
  text (character bigrams ≥ 0.6) and very similar text in a neighbouring block (≥ 0.8). The table is reusable,
  e.g. from the previous keyed 00–19 to a new conversion (`source/@file`).
- **Result:** 3298 of 3406 keys transferred (97 %), no conflicts; the result differs from
  `text/output/tei/…-00-19.xml` only in `@key`. An independent Python prototype (difflib alignment) agreed on
  3274 of 3291 pairs, the rest being duplicate old IDs with identical text. The 108 untransferred keys are
  listed in the report: 5 from the dedication (missing in 00–19), most others entities no longer tagged in
  00–19.

## 2026-11-29 – Inserting Wikidata keys into the edition by ranges of chapters

- **Request:** make it easy to apply `bne:insert-wikidata-to-edition` to further chapters (ranges 00-07, 08-15,
  16-19, 17-19), with a report of the matching; keys are inserted into the per-range TEI files.
- **What:** the step moved from `src/run/balbin-openrefine-to-tei.xpl` (where it was run by two hand-written,
  disabled `p:group`s) to the library `src/xproc/balbin-wikidata.xpl`; new run pipeline
  `src/run/balbin-insert-wikidata.xpl` (launchers `insert-wikidata.ps1` / `.sh`) driven by
  `src/data/wikidata-insertion.xml`; new stylesheets `open-refine-json-to-items.xsl` and
  `tei-insert-wikidata-keys.xsl` (replaces `tei-add-key-to-id.xsl`). Output goes to
  `local/edition/text/wikidata/{tei,reports}` instead of overwriting `text/publisher/tei`.
- **Why / behaviour changes:**
  - duplicate `@xml:id`s are resolved by text, page and context instead of giving all elements the key of the
    last row (wrong key for `per.01.01` in 00-07);
  - unmatched, ambiguous or conflicting rows get no key and are listed in a report (before: silently dropped);
  - old `wikidata-` keys of the source are replaced, so the result reflects the current exports;
  - the hard-coded renaming of the dedication `div.01` → `div.01-ded` was dropped (no-op with the current
    conversion; the April 2026 file of 00-07 already has it).
- **Result** (checked against the April 2026 files in `text/publisher/tei`): the outputs differ from their
  sources only in `@key`; 00-07: 421 keys (415 unchanged, 5 added, 1 corrected), 08-15: 1745 (1266 unchanged,
  479 added from exports updated after April); 16-19: 687, 17-19: 553; no row unmatched.

## 2026-11-07 – DOCX → TEI conversion check

- **Request:** review the translation (preface and chapters I–XIX) and check whether some of the problems were
  caused by the DOCX → TEI conversion; keep the comparison as a repeatable test.
- **What:** added `src/python/compare_docx_tei.py` and the launchers `src/run/check-conversion.ps1` / `.sh`;
  described in `docs/conversion-check.md`.
- **Why:** the comparison of `MM_II_00-19_po_korr_2026_1106.docx` with its TEI showed losses in the conversion
  (missing front matter, dropped hyperlinks, a tripled note, a lost note, misplaced line breaks, lost spaces at
  comment boundaries). The script makes these visible after every conversion run. The conversion itself was
  not changed.
- The review documents for the editors (outside the repository) are in
  `../local/edition/text/input/docx/revision/`.
