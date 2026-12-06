<!-- source-version: 2026-12-06T22:48:04 -->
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
- Soubory `local.*` (`src/run/local.README.md`, `src/run/local.open-refine.xpl`) jsou v pracovním stromu, ale
  neverzují se (`.gitignore`, od 2026-12-06); nikdy je nepřidávej do commitu.
- `../balbin-miscellanea-edition.xpr` – projekt oXygenu; sesterské repozitáře `balbin-miscellanea-web-app`,
  `-web-data` obsahují publikovanou aplikaci TEI Publisher (`https://balbin.nacr.cz/exist/apps/balbin`).
- `_/debug/` (ignorováno gitem) – mezivýsledky; výchozí `debug-path` spouštěcích pipeline.

## Spouštění

Pipeline se spouštějí procesorem **MorganaXProc-IIIse** (konektory Saxon 13). `src/run/config.xml` je projektová
konfigurace Morgany (Saxon 13, typy médií pro `.rels` a `.ixml`); případně ji předej jako *první* argument
(`-config=config.xml`), jinak platí konfigurace celého počítače. Spouštěcí skripty jsou ve `src/scripts/` (`.ps1`
a `.sh` se stejným chováním i parametry, `-Help` / `--help`); nemění pracovní složku a pipelinu i `config.xml`
předávají absolutní cestou:

```powershell
src/scripts/conversion.ps1 -Range 00-19
src/scripts/facsimiles.ps1
Morgana "-config=src/run/config.xml" src/run/balbin-conversion.xpl -option:range=17-19
```

Relativní cesty ve volbách pipeline (`-option:…`, parametry skriptů jako `-DebugPath`) se vyhodnocují vůči
pipelině ve `src/run/`, ne vůči aktuální složce; cesty pro spouštěče v Pythonu (`check-conversion`, `revision`)
jsou relativní k aktuální složce.

Konfigurace je ve `src/data/`, ne v pipelinách, tam, kde už byla přesunuta: rozsahy kapitol pro
`balbin-conversion.xpl`, `balbin-entities.xpl` a `local.open-refine.xpl` v `conversion.xml` (ve všech třech
volba `range`), rozsahy pro fáze s Wikidaty ve `wikidata-insertion.xml`; cesty v těchto souborech jsou relativní
k jejich `xml:base` (`local/edition`). Ostatní spouštěcí pipeline se zatím **nastavují úpravou souboru**:
`p:document` portu `source` (zakomentované alternativy slouží jako historie), volby a to, které volání je aktivní,
pomocí `p:use-when="true()|false()"` u volání kroků na nejvyšší úrovni.

Dokumentaci pipeline (`doc/README.{md,html,xml}`, generovaná – needitovat ručně) přegeneruje
`doc/documentation.xpl` (používá `xdoc-xpc-lib`).

## Architektura

- `src/run/*.xpl` – vstupní pipeline (jedna na každou fázi), s vnitřními `p:declare-step` specifickými pro fázi:
  - `balbin-conversion.xpl` (spouštěče `conversion.{ps1,sh}`) – DOCX → TEI → odvozené formáty (hlavní fáze);
    rozsahy kapitol ve `src/data/conversion.xml`, neznámá hodnota `range` skončí chybou `bcl:unknown-range`.
  - `balbin-entities.xpl` – morfologická analýza entit pomocí UDPipe (z `libri-augmentati`); čte seznamy entit
    rozsahu `range` (`text/output/open-refine/{range}/`).
  - `local.open-refine.xpl`, `balbin-openrefine.xpl` – příprava a párování dat entit pro OpenRefine, včetně
    párování entit před redakčními úpravami a po nich; `local.open-refine.xpl` bere soubory rozsahu `range`
    z `conversion.xml`.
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
  - `balbin-facsimiles.xpl` (spouštěče `facsimiles.{ps1,sh}`) – stáhne obrazy stran uvedené ve
    `src/data/facsimiles.xml`; `balbin-resources.xpl` (spouštěče `resources.{ps1,sh}`) – tabulky entit → TEI se
    záznamy z Wikidat.
  - `balbin-materials.xpl` (přejmenování obrazů stran, prefix `bcm`), `balbin-docx.xpl` (diagnostický výpis
    částí OOXML) – samostatné pipeline s vlastními kroky, běžně se nespouštějí.
- `src/scripts/` – spouštěcí skripty (`.ps1` + `.sh`) pro spouštěcí pipeline a nástroje v Pythonu.
- `src/xproc/*-xpc-lib.xpl` – knihovny kroků (`p:library`, názvy souborů končí na `-xpc-lib.xpl`). Prefixy
  jmenných prostorů: `bcl` konverze (`balbin-conversion-xpc-lib.xpl`), `bne` Wikidata
  (`balbin-wikidata-xpc-lib.xpl`), `br` zdroje (`balbin-resources-xpc-lib.xpl`).
- Každá pipeline, knihovna i krok má dvojjazyčnou dokumentaci v `p:documentation`; nepoužívaný nebo nedokončený
  kód zatím zůstává a je označen komentářem `TODO` s vysvětlením.
- Jádrem je `bcl:translation-xml-to-tei`: lineární řetězec asi 25 kroků `p:xslt` (`src/xslt/conversion/*.xsl`), za
  každým následuje `xlog:store … step="N"`, který při nastaveném `debug-path` uloží mezivýsledek do složky pro
  ladění. Na pořadí záleží; novou transformaci vlož do tohoto řetězce s vlastním číslem kroku.
- Průběh v `bcl:convert-directory`: výpis DOCX odpovídajících `file-filter` → pro každý soubor
  `bcl:docx-to-xml` (`docx-xpc-lib`) → `bcl:translation-xml-to-tei` → `bcl:merge-chapters` (přidá `<facsimile>`
  ze `src/data/facsimiles.xml`) → `bcl:change-format` větví podle `target-format`
  (`tei-publisher`, `jinn-tap`, `annotation`, `open-refine`, `plain-text`).
- Typy entit používané ve fázích OpenRefine/Wikidata: `noble-houses`, `persons`, `places`, `organizations`.
- Podsložky `src/xslt/` odpovídají fázím (`conversion/` – řetězec `bcl:translation-xml-to-tei` a
  `bcl:docx-to-xml`, `export/` – odvozené formáty `bcl:change-format`, `merge/`, `open-refine/`, `wikidata/`,
  `materials/`, `resources/`, `common/`); šablona, která čte soubory relativní cestou (např. `doc('../../data/…')`
  v `translation-xml-to-tei.xsl`), ji vyhodnocuje vůči svému umístění; `_open-refine-columns.xsl` je vkládaný modul, ne samostatná šablona.
- `src/xquery/` – samostatné skripty XQuery s externími proměnnými, jejichž výchozí hodnoty ukazují do `../local`.
- `src/python/compare_docx_tei.py` (spouštěče `src/scripts/check-conversion.{ps1,sh}`) – regresní kontrola konverze
  DOCX → TEI: porovnává znění zdrojového DOCX a výstupního TEI (jen standardní knihovna); viz
  `docs/conversion-check.md`.
- `src/python/revision/` (spouštěče `src/scripts/revision.{ps1,sh}`) – redakční kontrola DOCX s překladem: kopie
  s komentáři Wordu, tečky v poznámkách jako sledované změny, přehled a tabulka citované literatury (Python + `lxml`,
  Node.js + `docx`); data knihy v `books/<kniha>/` (interní, ignorovaná gitem); viz `docs/revision.md`.
- `src/data/` – vstupy a konfigurace projektu (seznam faksimilí, konfigurace NLP, rozsahy kapitol konverze,
  rozsahy pro vkládání klíčů z Wikidat); `src/etalon/` – referenční výstupy;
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
- Textové soubory v pracovním stromu mají LF; git je převádí na CRLF (`core.autocrlf`). Výjimky
  v `.gitattributes`: `.sh` vždy LF, `.ps1`/`.cmd`/`.bat` vždy CRLF (jinak ve Windows nefungují); Write/Edit
  zapisují LF, proto `.ps1` po každé změně převeď zpět na CRLF.
