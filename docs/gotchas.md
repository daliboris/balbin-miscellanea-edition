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
- **Word COM `Document.Revisions` counts only the main text:** tracked changes in footnotes are in
  `Document.StoryRanges(2).Revisions` (2 = footnotes story). The dots copy of MISC II/2 shows 0 revisions in
  `Document.Revisions` but 63 in the footnotes story (checked 2026-11-30).
- **The translation DOCX may contain unaccepted tracked changes** (Animadversiones, 2026-12-06: 32 insertions,
  12 deletions by the editors). Rejecting *all* changes of the dots copy also rejects these, so `verify_texts.py`
  rejects only changes by „Claude (kontrola)“; the text for reading (`docx_text.txt`) shows the changes accepted.
- **`pwsh -File script.ps1 -Stage a,b`** passes `a,b` to a `[string[]]` parameter as one string (in contrast to
  calling the script from a PowerShell prompt); `revision.ps1` therefore splits the values at commas.
- **Footnote dots and ordinals:** in Czech the period of an ordinal also ends the sentence, so removing the final
  period of a margin note such as „Marg.: VII. Jindřich III.“ breaks the ordinal; `dots.py` keeps such periods.
- **Do not put derived DOCX files into `text/input/docx` itself:** `balbin-conversion.xpl` selects input files
  by regular expressions such as `^.*00-19(_.)?[^%\s]*\.*`, which would also match e.g.
  `MM_II_00-19_…_revize.docx`. Review copies live in the subfolder `revision/`, which `p:directory-list`
  (default `max-depth` 1) does not read.
- **Entity IDs (`@xml:id`) are not stable between conversions.** `bne:insert-wikidata-to-edition` matches the
  `ID` column of the OpenRefine exports to `@xml:id` in the TEI, so keys can only be inserted into the TEI file
  the annotation was made from. Checked 2026-11-28: none of the 420 IDs of the `-00-07-` exports occur in the
  current `text/output/tei/…-00-07.xml` (older scheme `plc.05.06` vs. `plc.div-05.p-…`), but 226 of them occur by
  chance in `…-08-10.xml`; the merged `…-00-19.xml` contains only 64 of the 1135 IDs of chapters 16–19. The
  TEI that chapters 00–07 were annotated on survives only as `text/publisher/tei/…-00-07.xml` (keyed in April
  2026), which is therefore the source of range `00-07` in `src/data/wikidata-insertion.xml`.
- **Duplicate entity IDs in the range files:** `text/output/tei/…-16-19.xml` has 183 entity IDs that occur more
  than once (e.g. `per.div-16.p-07.01` for two different persons), `text/publisher/tei/…-00-07.xml` one
  (`per.01.01`: Aristotle and Adolf Vratislav ze Šternberka); `…-08-15.xml` and `…-17-19.xml` have none
  (checked 2026-11-29). The old step gave every element with the ID the key of the *last* matching row, so
  Adolf Vratislav got Aristotle's `Q868`. `tei-insert-wikidata-keys.xsl` tells the elements apart by text
  (Originál), page (Edice) and context (Kontext); all 687 rows of 16–19 are resolved.
- **Chapter ranges in export names differ by entity type:** persons and noble houses of chapters 16–19 are in
  `*-16-19-*` files and match `…-16-19.xml`; places and organizations are in `*-17-19-*` files and match all
  their IDs only in `…-17-19.xml` (185 of 553 in `…-16-19.xml`). Hence two ranges `16-19` and `17-19` that
  overlap in chapters XVII–XIX. `Balbin-rody-00-07-II_.json` is a byte-identical copy of
  `Balbin-rody-00-07-II.json`; the filters end with `II\.json$`, which leaves it out.
- **Export file filter:** `^.*-00-07-.*-II\.json$` misses `Balbin-mista-00-07-II.json` (the hyphen before `II`
  is already consumed by `-00-07-`); use `^.*-00-07-.*II\.json$`.
- **Chapter `@xml:id`s differ between the range files and the merged file:** each range file numbers its chapter
  divs from its own start (`…-08-15.xml`: `div.01` = chapter VIII; `…-00-07.xml`: `div.01` = chapter I), while
  `…-00-19.xml` has `div.00` = chapter I … `div.18` = chapter XIX. Match chapters by the Roman numeral at the
  start of `head`, not by `@xml:id`.
- **`Morgana -config=config.xml …` in PowerShell** splits the argument at the dot (Morgana then looks for
  `src/run/config` and a pipeline `.xml`); quote it: `Morgana "-config=config.xml" …` (verified 2026-11-29).
- **What `text/output/tei/…-00-19.xml` lacks compared with the range files** (found 2026-11-29 when
  transferring keys): the dedication (`front` has no `div`; 5 keys of 00–07 cannot be transferred) and the
  tagging of some entities whose text is still there (e.g. two `Cromerus` in chapter II, the second
  `Švihovští` in chapter VI). Such keys are listed under `bne:keyed-unmatched` in
  `text/wikidata/reports/00-19.report.xml`; they can only be restored by tagging the entity again.
- **Paragraph numbers are not stable either:** in chapters VIII–XV, 00–19 has 6 paragraphs fewer than the range
  file (merged paragraphs), so the `p-NN` part of the IDs shifts from there on; aligning paragraphs by text
  works, comparing their numbers does not. Paragraphs inside notes must not be treated as blocks (it made the
  alignment much worse).
- **Local keys (`balbin-<type>-<slug>`) depend on the names in OpenRefine and on the order of the rows.** The
  slug is made from the column `Wikidata` (or `Identifikátor`), so renaming an entity in OpenRefine changes its
  key; entities of the same type with the same slug are numbered (`-2`, `-3`, …) in the order of their first row
  (ranges in the order of `src/data/wikidata-insertion.xml`, files by name), so adding or removing rows can
  renumber them. Always regenerate the keyed TEI files and the registers together. Rows without any
  supplementary data (VIAF, …, Identifikátor) are never merged, even with the same name (1291 rows → 1252 keys,
  checked 2026-11-29); merging is done in OpenRefine (same supplementary data or the column `Identifikátor`).
  Rows with the same name but slightly different supplementary data stay separate: "Zbyněk z Hazmburka
  (+1463)" has three keys (`balbin-person-zbynek-z-hazmburka-1463`, `…-1463-2`, `…-1463-3`) because the column
  Literatura differs; the trailing `1463` comes from the name, `-2`/`-3` are the numbering.
- **Duplicate `@xml:id`s in the registers** end up in `*.full.xml` (stage `embed` only reports them):
  `wikidata-Q10857388` (Zbyněk Berka z Dubé) is twice in `persons.xml` and `wikidata-Q339592` (Černčičtí
  z Kácova) is both a person and a noble house (checked 2026-11-29). The duplicates come from the OpenRefine
  exports (the same Wikidata item in two rows or two entity types); fix them there or in the registers before
  validating the full document.
- **Relative paths in launch scripts:** paths passed to a pipeline (`-option:…`, script parameters such as
  `-DebugPath`, `-OutputDirectory`) are resolved by the pipeline against its own location (`src/run/`), not
  against the current directory; paths given to the Python launchers are relative to the current directory. The
  scripts therefore must not `cd`: a changed working directory would silently change the meaning of the paths
  typed by the user.
- **Paths in `src/data/*.xml` configurations are relative to their `xml:base`** (`../../../local/edition/`);
  `base-uri(/*)` returns that directory, not the configuration file (use `p:document-property(/, 'base-uri')`
  for messages).
- **Results of `balbin-entities.xpl` are archived by hand** into dated subfolders of `entities/data`
  (`2026-05-10`, …, `2026-09-13`), so the default `entities-directory` of `local.open-refine.xpl`
  (`entities/data`) usually holds no `persons.xml` etc. and the pipeline fails with `FODC0005`; pass the folder
  of the right run (`-option:entities-directory=../../../local/edition/entities/data/2026-09-13`).
- **A relative URI passed as a stylesheet parameter is resolved against the stylesheet**, not the pipeline:
  `open-refine-find-processed.xsl` calls `doc($wikidata-uri)`, so the former value
  `../../../../local/edition/…` was relative to `src/xslt/open-refine/`. Pass absolute URIs to stylesheets.
- **PowerShell scripts need CRLF.** `.gitattributes` keeps `.ps1`, `.cmd` and `.bat` in CRLF and `.sh` in LF,
  but Write/Edit tools write LF: convert `.ps1` back to CRLF after every change.
