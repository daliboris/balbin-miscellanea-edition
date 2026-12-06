# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Digital edition of Bohuslav Balbín, *Miscellanea historica Regni Bohemiae*, Decas II, Liber I/II (GAČR project
GA24-10417S). The repository holds only the **processing code**: XProc 3.0 pipelines, XSLT 3.0 stylesheets and a
few XQuery 3.1 scripts that turn the Czech translation (Word DOCX, one file per range of chapters) into TEI and
into data for entity annotation (OpenRefine, UDPipe/NameTag, Wikidata). There is no build system, linter or test
runner.

## Layout outside the repository

Pipelines read and write via relative paths that leave the repo:

- `../local/edition/...` (sibling of this repo, not versioned) – input DOCX (`text/input/docx`), outputs
  (`text/output/{tei,jinn-tap,open-refine,annotation}`), entity data (`entities/...`). The full directory map
  and the manual workflow are in `src/run/local.README.md` (Czech) – read it before running anything.
- `local.*` files (`src/run/local.README.md`, `src/run/local.open-refine.xpl`) are kept in the working tree but
  not versioned (`.gitignore`, since 2026-12-06); never add them to a commit.
- `../balbin-miscellanea-edition.xpr` – oXygen project; sibling repos `balbin-miscellanea-web-app`,
  `-web-data` hold the published TEI Publisher app (`https://balbin.nacr.cz/exist/apps/balbin`).
- `_/debug/` (git-ignored) – intermediate results; the default `debug-path` of the run pipelines.

## Running

Pipelines are run with **MorganaXProc-IIIse** (Saxon 13 connectors). `src/run/config.xml` is a project Morgana
config (Saxon 13, media types for `.rels` and `.ixml`); pass it as the *first* argument (`-config=config.xml`)
if needed, otherwise the machine-wide config applies. Launch scripts are in `src/scripts/` (`.ps1` and `.sh` with the
same behaviour and parameters, `-Help` / `--help`); they don't change the working directory and pass the pipeline
and `config.xml` as absolute paths:

```powershell
src/scripts/conversion.ps1 -Range 00-19
src/scripts/facsimiles.ps1
Morgana "-config=src/run/config.xml" src/run/balbin-conversion.xpl -option:range=17-19
```

Relative paths in pipeline options (`-option:…`, script parameters such as `-DebugPath`) are resolved against the
pipeline in `src/run/`, not the current directory; paths given to the Python launchers (`check-conversion`,
`revision`) are relative to the current directory.

Configuration lives in `src/data/`, not in the pipelines, where it has been moved so far: the chapter ranges of
`balbin-conversion.xpl`, `balbin-entities.xpl` and `local.open-refine.xpl` in `conversion.xml` (option `range`
in all three), those of the Wikidata stages in `wikidata-insertion.xml`; paths in these files are relative to
their `xml:base` (`local/edition`). Other run pipelines are still **configured by editing the file**: the
`source` port's `p:document` (commented-out alternatives are kept as history), options, and which call is active
via `p:use-when="true()|false()"` on the top-level step invocations.

Regenerate pipeline documentation (`doc/README.{md,html,xml}`, generated – don't edit by hand) with
`doc/documentation.xpl` (uses `xdoc-xpc-lib`).

## Architecture

- `src/run/*.xpl` – entry pipelines (one per workflow stage), with inner `p:declare-step`s specific to that stage:
  - `balbin-conversion.xpl` (launchers `conversion.{ps1,sh}`) – DOCX → TEI → derived formats (main stage);
    chapter ranges in `src/data/conversion.xml`, an unknown `range` fails with `bcl:unknown-range`.
  - `balbin-entities.xpl` – morphological analysis of entities via UDPipe (from `libri-augmentati`); reads the
    lists of entities of `range` (`text/output/open-refine/{range}/`).
  - `local.open-refine.xpl`, `balbin-openrefine.xpl` – prepare/pair entity data for OpenRefine, incl. pairing
    entities before and after editorial changes; `local.open-refine.xpl` takes the files of `range` from
    `conversion.xml`.
  - `balbin-openrefine-to-tei.xpl` (launchers `openrefine-to-tei.{ps1,sh}`) – OpenRefine JSON export →
    Wikidata download → TEI registers → registers embedded in the `standOff` of the keyed texts of the transfers
    (`*.full.xml`, `tei-embed-registers.xsl`), merged export; the option `stages` (`download convert embed
    merge`) selects the stages.
  - `balbin-insert-wikidata.xpl` (launchers `insert-wikidata.{ps1,sh}`) – inserts `@key="wikidata-Q…"` from the
    OpenRefine exports into the TEI edition range by range; rows without a WikidataID get a local key
    `balbin-<type>-<slug>` (assigned over all ranges at once, `open-refine-assign-local-keys.xsl`; the same keys
    get register entries in `bne:convert-wikidata-to-tei`); ranges, input and output files are configured in
    `src/data/wikidata-insertion.xml`, each run writes a matching report per range.
  - `balbin-transfer-wikidata.xpl` (launchers `transfer-wikidata.{ps1,sh}`) – carries those keys into a newer
    TEI file with different entity IDs (chapters 00–19) via conversion tables of IDs (`bne:transfer` in the
    same configuration).
  - `balbin-facsimiles.xpl` (launchers `facsimiles.{ps1,sh}`) – downloads the page images listed in
    `src/data/facsimiles.xml`; `balbin-resources.xpl` (launchers `resources.{ps1,sh}`) – tables of entities →
    TEI with Wikidata records.
  - `balbin-materials.xpl` (renaming page images, prefix `bcm`), `balbin-docx.xpl` (diagnostic dump of OOXML
    parts) – standalone pipelines with their own steps, not run regularly.
- `src/scripts/` – launch scripts (`.ps1` + `.sh`) for the run pipelines and the Python tools.
- `src/xproc/*-xpc-lib.xpl` – step libraries (`p:library`, file names end in `-xpc-lib.xpl`). Namespace
  prefixes: `bcl` conversion (`balbin-conversion-xpc-lib.xpl`), `bne` Wikidata (`balbin-wikidata-xpc-lib.xpl`),
  `br` resources (`balbin-resources-xpc-lib.xpl`).
- Every pipeline, library and step has bilingual documentation in `p:documentation`; unused or unfinished code
  is kept for now and marked with a `TODO` comment explaining why.
- `bcl:translation-xml-to-tei` is the core: a linear chain of ~25 `p:xslt` steps (`src/xslt/conversion/*.xsl`), each
  followed by `xlog:store … step="N"` that dumps the intermediate document into the debug directory when
  `debug-path` is set. Order matters; when adding a transformation, insert it into this chain with its own
  step number.
- Flow in `bcl:convert-directory`: list DOCX matching `file-filter` → per file `bcl:docx-to-xml`
  (`docx-xpc-lib`) → `bcl:translation-xml-to-tei` → `bcl:merge-chapters` (adds `<facsimile>` from
  `src/data/facsimiles.xml`) → `bcl:change-format` fans out by `target-format`
  (`tei-publisher`, `jinn-tap`, `annotation`, `open-refine`, `plain-text`).
- Entity types used throughout the OpenRefine/Wikidata stages: `noble-houses`, `persons`, `places`,
  `organizations`.
- `src/xslt/` subfolders mirror the stages (`conversion/` – the chain of `bcl:translation-xml-to-tei` and
  `bcl:docx-to-xml`, `export/` – derived formats of `bcl:change-format`, `merge/`, `open-refine/`, `wikidata/`,
  `materials/`, `resources/`, `common/`); a stylesheet that reads files by a relative path (e.g. `doc('../../data/…')`
  in `translation-xml-to-tei.xsl`) resolves it against its own location; `_open-refine-columns.xsl` is an included module, not a standalone stylesheet.
- `src/xquery/` – standalone XQuery scripts with external variables defaulting to files in `../local`.
- `src/python/compare_docx_tei.py` (launchers `src/scripts/check-conversion.{ps1,sh}`) – regression check of the
  DOCX → TEI conversion: compares the wording of the source DOCX and the TEI output (standard library only);
  see `docs/conversion-check.md`.
- `src/python/revision/` (launchers `src/scripts/revision.{ps1,sh}`) – editors' review of a translation DOCX:
  copy with Word comments, footnote periods as tracked changes, overview and table of cited literature
  (Python + `lxml`, Node.js + `docx`); book data in `books/<book>/` (internal, git-ignored); see
  `docs/revision.md`.
- `src/data/` – project inputs and configuration (facsimile list, NLP config, chapter ranges of the conversion,
  ranges for inserting Wikidata keys);
  `src/etalon/` – reference outputs; `src/tests/` – ad-hoc inputs for reproducing issues (no automated suite).
- `docs/` – `conversion-check.md`, `revision.md`, `changes.md` (behaviour changes), `gotchas.md` (pitfalls, e.g. DOCX vs. TEI
  note numbering); each with a Czech `.cz.md` translation.

## Submodules (`src/includes/`)

Own XProc libraries `log-xpc-lib` (`xlog:store`), `docx-xpc-lib`, `file-system-xpc-lib`, `text-xpc-lib`,
`xdoc-xpc-lib`, plus `libri-augmentati` (Moravian Library; UDPipe/NameTag/TEI steps). After cloning run
`git submodule update --init`. Change them in their own repositories, not here.

## Conventions

- Pipeline and step documentation is bilingual XHTML in `p:documentation`: `<xhtml:section xml:lang="en">`
  then `xml:lang="cs"`; many English sections are still empty.
- Each step has `debug-path` (`xs:string?`) and `base-uri` (`static-base-uri()`) options, passed down to
  callees; `$debug` is `$debug-path || '' ne ''`.
- Text files in the working tree are LF; git converts them to CRLF (`core.autocrlf`). Exceptions in
  `.gitattributes`: `.sh` always LF, `.ps1`/`.cmd`/`.bat` always CRLF (they fail on Windows otherwise); Write/Edit
  produce LF, so convert `.ps1` back to CRLF after every change.
