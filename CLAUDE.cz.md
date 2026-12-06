<!-- source-version: 2026-12-06T13:28:20 -->
# CLAUDE.md

Tento soubor obsahuje pokyny pro Claude Code (claude.ai/code) pro práci s kódem v tomto repozitáři.

## Projekt

Digitální edice díla Bohuslava Balbína *Miscellanea historica Regni Bohemiae*, Decas II, Liber I/II (projekt
GAČR GA24-10417S). Repozitář obsahuje pouze **zpracovatelský kód**: pipeline XProc 3.0, šablony XSLT 3.0 a
několik skriptů XQuery 3.1, které převádějí český překlad (dokumenty Word DOCX, jeden soubor na rozsah kapitol)
do TEI a do dat pro anotaci entit (OpenRefine, UDPipe/NameTag, Wikidata). Nemá build systém, linter ani
spouštěč testů.

## Struktura mimo repozitář

Pipeline čtou a zapisují přes relativní cesty, které vedou mimo repozitář:

- `../local/edition/...` (vedle tohoto repozitáře, neverzováno) – vstupní DOCX (`text/input/docx`), výstupy
  (`text/output/{tei,jinn-tap,open-refine,annotation}`), data entit (`entities/...`). Úplná mapa složek a ruční
  postup jsou v `src/run/local.README.md` (česky) – přečti si ho, než cokoli spustíš.
- `../balbin-miscellanea-edition.xpr` – projekt oXygenu; sesterské repozitáře `balbin-miscellanea-web-app`,
  `-web-data` obsahují publikovanou aplikaci TEI Publisher (`https://balbin.nacr.cz/exist/apps/balbin`).
- `_/debug/` (ignorováno gitem) – mezivýsledky; výchozí `debug-path` spouštěcích pipeline.

## Spouštění

Pipeline se spouštějí procesorem **MorganaXProc-IIIse** (konektory Saxon 13). `src/run/config.xml` je projektová
konfigurace Morgany (Saxon 13, typy médií pro `.rels` a `.ixml`); případně ji předej jako *první* argument
(`-config=config.xml`), jinak platí konfigurace celého počítače. Stávající spouštěče `.cmd` běží ze `src/run/`:

```powershell
cd src/run
Morgana "-config=config.xml" balbin-conversion.xpl
Morgana balbin-facsimiles.xpl -input:source=../data/facsimiles.xml -option:output-directory=../../../local/edition -option:debug-path=../../_/debug
```

Většina spouštěcích pipeline se **nastavuje úpravou souboru**, ne volbami z příkazové řádky: `p:document` portu
`source` (zakomentované alternativy slouží jako historie), volby jako `chapters` a to, které volání je aktivní,
pomocí `p:use-when="true()|false()"` u volání kroků na nejvyšší úrovni. Přidání nového rozsahu kapitol do
`balbin-conversion.xpl` znamená rozšířit řetězec `if … else if` v `$key` i mapu `$params`.

Dokumentaci pipeline (`doc/README.{md,html,xml}`, generovaná – needitovat ručně) přegeneruje
`doc/documentation.xpl` (používá `xdoc-xpc-lib`).

## Architektura

- `src/run/*.xpl` – vstupní pipeline (jedna na každou fázi), s vnitřními `p:declare-step` specifickými pro fázi:
  - `balbin-conversion.xpl` – DOCX → TEI → odvozené formáty (hlavní fáze).
  - `balbin-entities.xpl` – morfologická analýza entit pomocí UDPipe (z `libri-augmentati`).
  - `local.open-refine.xpl`, `balbin-openrefine.xpl` – příprava a párování dat entit pro OpenRefine, včetně
    párování entit před redakčními úpravami a po nich.
  - `balbin-openrefine-to-tei.xpl` (spouštěče `openrefine-to-tei.{ps1,sh}`) – export JSON z OpenRefine →
    stažení Wikidat → rejstříky TEI → rejstříky vložené do `standOff` textů s klíči vzniklých přenosem
    (`*.full.xml`, `tei-embed-registers.xsl`), sloučený export; volba `stages` (`download convert embed merge`)
    vybírá fáze.
  - `balbin-insert-wikidata.xpl` (spouštěče `insert-wikidata.{ps1,sh}`) – vloží `@key="wikidata-Q…"` z exportů
    OpenRefine do edice TEI po rozsazích kapitol; řádky bez WikidataID dostanou lokální klíč
    `balbin-<typ>-<slug>` (přidělovaný najednou pro všechny rozsahy, `open-refine-assign-local-keys.xsl`; pro
    tytéž klíče vytvoří záznamy v rejstřících `bne:convert-wikidata-to-tei`); rozsahy, vstupní a výstupní soubory
    jsou nastaveny v `src/data/wikidata-insertion.xml`, každý běh zapíše pro každý rozsah report o párování.
  - `balbin-transfer-wikidata.xpl` (spouštěče `transfer-wikidata.{ps1,sh}`) – přenese tyto klíče do novějšího
    souboru TEI s jinými identifikátory entit (kapitoly 00–19) pomocí převodních tabulek identifikátorů
    (`bne:transfer` ve stejné konfiguraci).
  - `balbin-facsimiles.xpl`, `balbin-resources.xpl`, `get-images-from-*.cmd` – obrazy stran / IIIF.
- `src/xproc/*.xpl` – knihovny kroků. Prefixy jmenných prostorů: `bcl` konverze
  (`balbin-conversion-library.xpl`), `bne` Wikidata (`balbin-wikidata.xpl`), `br` zdroje, `bcm` materiály.
- Jádrem je `bcl:translation-xml-to-tei`: lineární řetězec asi 25 kroků `p:xslt` (`src/xslt/tei-*.xsl`), za
  každým následuje `xlog:store … step="N"`, který při nastaveném `debug-path` uloží mezivýsledek do složky pro
  ladění. Na pořadí záleží; novou transformaci vlož do tohoto řetězce s vlastním číslem kroku.
- Průběh v `bcl:convert-directory`: výpis DOCX odpovídajících `file-filter` → pro každý soubor
  `bcl:docx-to-xml` (`docx-xpc-lib`) → `bcl:translation-xml-to-tei` → `bcl:merge-chapters` (přidá `<facsimile>`
  ze `src/data/facsimiles.xml`) → `bcl:change-format` větví podle `target-format`
  (`tei-publisher`, `jinn-tap`, `annotation`, `open-refine`, `plain-text`).
- Typy entit používané ve fázích OpenRefine/Wikidata: `noble-houses`, `persons`, `places`, `organizations`.
- Podsložky `src/xslt/` odpovídají fázím (`open-refine/`, `wikidata/`, `merge/`, `materials/`, `resources/`,
  `common/`); `_open-refine-columns.xsl` je vkládaný modul, ne samostatná šablona.
- `src/xquery/` – samostatné skripty XQuery s externími proměnnými, jejichž výchozí hodnoty ukazují do `../local`.
- `src/python/compare_docx_tei.py` (spouštěče `src/run/check-conversion.{ps1,sh}`) – regresní kontrola konverze
  DOCX → TEI: porovnává znění zdrojového DOCX a výstupního TEI (jen standardní knihovna); viz
  `docs/conversion-check.md`.
- `src/python/revision/` (spouštěče `src/run/revision.{ps1,sh}`) – redakční kontrola DOCX s překladem: kopie
  s komentáři Wordu, tečky v poznámkách jako sledované změny, přehled a tabulka citované literatury (Python + `lxml`,
  Node.js + `docx`); data knihy v `books/<kniha>/` (interní, ignorovaná gitem); viz `docs/revision.md`.
- `src/data/` – vstupy projektu (seznam faksimilí, konfigurace NLP, rozsahy pro vkládání klíčů z Wikidat); `src/etalon/` – referenční výstupy;
  `src/tests/` – příležitostné vstupy pro reprodukci chyb (žádná automatická sada).
- `docs/` – `conversion-check.md`, `revision.md`, `changes.md` (změny chování), `gotchas.md` (úskalí, např. číslování poznámek
  v DOCX a v TEI); ke každému český překlad `.cz.md`.

## Submoduly (`src/includes/`)

Vlastní knihovny XProc `log-xpc-lib` (`xlog:store`), `docx-xpc-lib`, `file-system-xpc-lib`, `text-xpc-lib`,
`xdoc-xpc-lib` a dále `libri-augmentati` (Moravská zemská knihovna; kroky UDPipe/NameTag/TEI). Po naklonování
spusť `git submodule update --init`. Měň je v jejich vlastních repozitářích, ne zde.

## Konvence

- Dokumentace pipeline a kroků je dvojjazyčné XHTML v `p:documentation`: `<xhtml:section xml:lang="en">`, pak
  `xml:lang="cs"`; mnoho anglických sekcí je zatím prázdných.
- Každý krok má volby `debug-path` (`xs:string?`) a `base-uri` (`static-base-uri()`), které předává volaným
  krokům; `$debug` je `$debug-path || '' ne ''`.
- Textové soubory v pracovním stromu mají LF; git je převádí na CRLF (`core.autocrlf`).
