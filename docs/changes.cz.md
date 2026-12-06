<!-- source-version: 2026-12-06T13:28:20 -->
# Změny

## 2026-12-06 – redakční kontrola Animadversiones ad clypeos

- **Požadavek:** provést redakční kontrolu (`docs/revision.md`) dokumentu
  `Balbin_Animadversiones-ad-clypeos_2026_1130_vecer.docx`.
- **Co:** data knihy v `src/python/revision/books/animadversiones/` (nálezy, bibliografie, texty přehledu; interní,
  nejsou v repozitáři); výstupy v `revision/Animadversiones/`. `src/python/revision/books/` je nyní ignorovaná
  gitem a data `misc-ii-2` byla odstraněna z commitu, který skripty přidal (dosud neodeslaného). `verify_texts.py` nyní
  odmítá jen změny z fáze teček a kapitola o tečkách v přehledu (`report.js`) už neobsahuje text specifický pro
  Liber II.
- **Proč:** DOCX obsahuje nepřijaté sledované změny redakce, takže dřívější kontrola (odmítnout všechny změny)
  hlásila falešný rozdíl; přehled vypisoval příklady marginálií z Liber II u každé knihy.

## 2026-11-30 – skripty pro redakční kontrolu překladu

- **Požadavek:** použít postup korektur z `MM_II_00-19_po_korr_2026_1106_BL.docx` na
  `MISC_II_2_pars I-IV_upr_MH_2026_1128_new_clean.docx`, potom skripty uložit a popsat.
- **Co:** nová složka `src/python/revision/` (skripty v Pythonu s `lxml`, generátory DOCX v Node.js s `docx`), data
  knihy v `src/python/revision/books/misc-ii-2/` (`book.json`, `findings.py`, `bib_spec.py`; interní, ignorovaná
  gitem), spouštěče `src/run/revision.{ps1,sh}` s fázemi `setup text dots review bib verify`, popis v `docs/revision.md`;
  `.gitignore` ignoruje `src/python/revision/node_modules/` a `__pycache__/`.
- **Proč:** skripty prvních dvou kol kontroly (Liber I, listopad 2026) byly jen v pracovních adresářích sezení
  a ztratily se; musely se obnovit z přepisů sezení. Obsah specifický pro knihu (nálezy, bibliografie, texty
  přehledu, rozdělení na části, vynechané poznámky) je teď oddělen od kódu.
- **Změna proti dřívějšímu postupu:** pravidlo pro tečky v poznámkách už neodebírá tečku, která patří k řadové
  číslovce nebo zkratce (17 marginálií v MISC II/2, např. „VII. Jindřich III.“).
- **Výsledek:** spouštěče reprodukují výstupy předané do `revision/MISC_II_2/` (252 komentářů, 63 sledovaných
  změn, 86 bibliografických údajů); konverzní pipeline se nemění.

## 2026-11-29 – vložení rejstříků do textu TEI

- **Požadavek:** přidat krok, který zkopíruje entity vygenerované z OpenRefine (`<tei:listPerson>` apod.) do
  `standOff` dokumentu TEI s textem jako nový dokument s příponou `.full.xml`.
- **Co:** nová fáze `embed` (krok `bne:embed-registers`) v `src/run/balbin-openrefine-to-tei.xpl`, spouští se po
  `convert` a před `merge`; nový styl `src/xslt/wikidata/tei-embed-registers.xsl`; spouštěče
  `openrefine-to-tei.{ps1,sh}` fázi přijímají. Texty jsou výsledky přenosů (`bne:transfer/@result`
  v `src/data/wikidata-insertion.xml`, nyní `text/wikidata/tei/miscellanea-decas-ii-liber-i-00-19.xml`); seznamy
  z `persons.xml`, `places.xml`, `noble-houses.xml` a `organizations.xml` se připojí na konec existujícího
  `standOff`, nebo se nový `standOff` vloží před `text`. Prvky se vytvoří znovu ve jmenném prostoru TEI bez
  prefixu `tei:` a bez nadbytečných deklarací jmenných prostorů ze souborů rejstříků.
- **Změna chování:** spuštění pipeline bez voleb nově provede i `embed` (výchozí `stages` je
  `download convert embed merge`).
- **Výsledek:** `…-00-19.full.xml` má 4 seznamy s 2693 entitami; jeho `text` je shodný se zdrojem. Duplicitní
  `@xml:id` se jen ohlásí (viz `docs/gotchas.cz.md`).

## 2026-11-29 – spouštění `balbin-openrefine-to-tei.xpl` skriptem

- **Požadavek:** umožnit spouštění pipeline skriptem místo úprav `p:use-when` u volání nejvyšší úrovně.
- **Co:** nové volby `stages` (oddělené mezerou `download convert merge`, výchozí všechny; spouštějí se vždy
  v tomto pořadí, `convert` čeká na `download`; neznámá fáze vyvolá `bne:unknown-stage` dřív, než se cokoli
  spustí), `configuration` (výchozí `../data/wikidata-insertion.xml`) a `force-conversion` (výchozí true, jako
  dosud); nové spouštěče `src/run/openrefine-to-tei.ps1` / `.sh` (`-Stages`, `-Cached`, `-DebugOutput`). Na
  výstupu jsou výsledky každé spuštěné fáze (`c:result/@stage`).
- **Změny chování:** samotné spuštění pipeline nyní provede všechny tři fáze (dříve byla zapnutá jen `merge`);
  `debug-path` je ve výchozím stavu prázdná (dříve vždy `../../_/debug/openrefine-to-tei`).
- **Ověřeno:** `convert merge` do dočasné složky vytvoří rejstříky s lokálními entitami, sloučený export je
  bajtově shodný se stávajícím; neznámá fáze zastaví běh bez zápisu výstupů. Fáze `download` spuštěna nebyla
  (stahuje jen dosud neuložené záznamy).

## 2026-11-29 – záznamy v rejstřících a klíče pro entity bez záznamu ve Wikidatech

- **Požadavek:** řádky exportů z OpenRefine bez WikidataID ze zpracování vypadly; i ony mají dostat záznam
  v TEI s vytvořeným identifikátorem, na který odkazují `tei:persName`, `tei:orgName` a `tei:placeName`
  v edici.
- **Co:** řádky bez WikidataID dostanou lokální klíč `balbin-<typ>-<slug>` (typy `person`, `noble-house`,
  `place`, `organization`; slug ze sloupce `Wikidata`). Nové šablony `open-refine-assign-local-keys.xsl`
  a `local-entities-to-tei.xsl`, nové kroky `bne:collect-open-refine-items` (všechny rozsahy
  `src/data/wikidata-insertion.xml` → řádky s klíči) a `bne:make-local-entities` v
  `src/xproc/balbin-wikidata.xpl`. `open-refine-json-to-items.xsl` nově vypisuje i typ entity, jméno
  a doplňující sloupce. `bne:insert-wikidata-to-edition` přebírá řádky na novém portu `items` (volba `range`)
  místo toho, aby exporty sám vypisoval; `balbin-insert-wikidata.xpl` ukládá tabulku jako
  `text/wikidata/reports/open-refine-items.xml`. `bne:convert-wikidata-to-tei` má novou volbu `configuration`
  a přidává lokální entity do rejstříků. Staré klíče `balbin-` se nahrazují stejně jako klíče `wikidata-` (také
  v `tei-insert-keys-from-maps.xsl`).
- **Seskupení (rozhodl uživatel):** řádky se stejným typem, jménem a totožnými, ne všemi prázdnými doplňujícími
  sloupci (VIAF, NK ČR AUT, CAM, Další autority, Literatura, Poznámka, Popis, Rejstřík, Anotace, Identifikátor)
  sdílejí jeden klíč; všechny ostatní řádky dostanou vlastní klíč. Vyplněný sloupec `Identifikátor` (plánovaný
  pro další fázi v OpenRefine) rozhoduje sám. Klíče se přidělují najednou pro všechny rozsahy, takže edice
  a rejstříky souhlasí.
- **Záznam v rejstříku:** jméno `type="main"` ze sloupce `Wikidata`, `type="sort"` ze sloupce `Rejstřík` nebo ze
  jména; poznámky ze sloupců Popis, Poznámka, Anotace, Literatura a Další autority (obsahuje-li víc než
  odkazy); `ptr` z VIAF, NK ČR AUT, CAM a z adres URL ve sloupci Další autority.
- **Výsledek** (zkušební běh 2026-11-29 do dočasné složky, výstupy v `local/edition` nebyly přegenerovány): 1291
  řádků → 1252 lokálních klíčů (person 1025, noble-house 163, organization 45, place 19); všechny řádky
  spárovány (00-07: vloženo 304 lokálních klíčů, 08-15: 605, 16-19: 317, 17-19: 65), klíče z Wikidat beze
  změny; každý lokální klíč v textu má záznam v rejstříku; přenos do 00–19 přenese vedle 3298 klíčů z Wikidat
  1230 lokálních klíčů.

## 2026-11-29 – přenos klíčů z Wikidat do kapitol 00–19

- **Požadavek:** přenést klíče ze souborů po rozsazích (00-07, 08-15, 16-19, 17-19) do sloučeného souboru 00–19,
  jehož identifikátory entit se liší (přečíslované kapitoly, sloučené odstavce, změněné pořadí entit), pomocí
  převodní tabulky mezi starými a novými identifikátory.
- **Co:** nové kroky `bne:map-entity-ids` (`tei-map-entity-ids.xsl`) a `bne:insert-keys-from-maps`
  (`tei-insert-keys-from-maps.xsl`) v `src/xproc/balbin-wikidata.xpl`; nová spouštěcí pipeline
  `src/run/balbin-transfer-wikidata.xpl` (spouštěče `transfer-wikidata.ps1` / `.sh`); `bne:transfer`
  a `maps-directory` v `src/data/wikidata-insertion.xml`. Výstupy: `text/wikidata/maps/<zdroj>-to-00-19.xml`,
  `text/wikidata/tei/…-00-19.xml`, `text/wikidata/reports/00-19.report.xml`.
- **Jak:** kapitoly podle římské číslice v `head`; bloky (děti `div`) zarovnané podle prvních slov nebo podle
  podobnosti slov; entity podle shodného textu (k-tý s k-tým), shodného textu v sousedním bloku, podobného
  textu (znakové bigramy ≥ 0,6) a velmi podobného textu v sousedním bloku (≥ 0,8). Tabulku lze použít znovu,
  např. z předchozího 00–19 s klíči do nové konverze (`source/@file`).
- **Výsledek:** přeneseno 3298 z 3406 klíčů (97 %), žádné konflikty; výsledek se od
  `text/output/tei/…-00-19.xml` liší jen v `@key`. Nezávislý prototyp v Pythonu (zarovnání difflib) se shodl
  ve 3274 z 3291 párů, zbytek jsou duplicitní stará ID se shodným textem. 108 nepřenesených klíčů je uvedeno
  v reportu: 5 z dedikace (v 00–19 chybí), většina ostatních jsou entity, které už v 00–19 nejsou označené.

## 2026-11-29 – vkládání klíčů z Wikidat do edice po rozsazích kapitol

- **Požadavek:** umožnit snadno použít `bne:insert-wikidata-to-edition` na další kapitoly (rozsahy 00-07, 08-15,
  16-19, 17-19) s reportem o párování; klíče se vkládají do souborů TEI po rozsazích.
- **Co:** krok se přesunul z `src/run/balbin-openrefine-to-tei.xpl` (kde ho spouštěly dvě ručně psané vypnuté
  skupiny `p:group`) do knihovny `src/xproc/balbin-wikidata.xpl`; nová spouštěcí pipeline
  `src/run/balbin-insert-wikidata.xpl` (spouštěče `insert-wikidata.ps1` / `.sh`) řízená souborem
  `src/data/wikidata-insertion.xml`; nové šablony `open-refine-json-to-items.xsl` a
  `tei-insert-wikidata-keys.xsl` (nahrazuje `tei-add-key-to-id.xsl`). Výstup jde do
  `local/edition/text/wikidata/{tei,reports}` místo přepisování `text/publisher/tei`.
- **Proč / změny chování:**
  - duplicitní `@xml:id` se rozlišují podle textu, strany a kontextu, místo aby všechny prvky dostaly klíč
    posledního řádku (chybný klíč u `per.01.01` v 00-07);
  - nespárované, nejednoznačné a konfliktní řádky klíč nedostanou a jsou uvedeny v reportu (dříve se tiše
    zahodily);
  - staré klíče `wikidata-` ve zdroji se nahradí, výsledek tedy odráží aktuální exporty;
  - odstraněno napevno zapsané přejmenování dedikace `div.01` → `div.01-ded` (se současnou konverzí nic
    nedělá; soubor 00-07 z dubna 2026 ho už obsahuje).
- **Výsledek** (ověřeno proti souborům z dubna 2026 v `text/publisher/tei`): výstupy se od zdrojů liší jen
  v `@key`; 00-07: 421 klíčů (415 beze změny, 5 přidaných, 1 opravený), 08-15: 1745 (1266 beze změny, 479
  přidaných z exportů aktualizovaných po dubnu); 16-19: 687, 17-19: 553; žádný řádek nezůstal nespárovaný.

## 2026-11-07 – kontrola konverze DOCX → TEI

- **Požadavek:** revize překladu (předmluva a kapitoly I–XIX) a ověření, zda část problémů nevznikla konverzí
  DOCX → TEI; porovnání ponechat jako opakovatelný test.
- **Co:** přidán `src/python/compare_docx_tei.py` a spouštěče `src/run/check-conversion.ps1` / `.sh`; popis
  v `docs/conversion-check.md`.
- **Proč:** porovnání `MM_II_00-19_po_korr_2026_1106.docx` s jeho TEI ukázalo ztráty při konverzi (chybějící
  úvodní část, ztracené hypertextové odkazy, ztrojená poznámka, ztracená poznámka, posunutá zalomení řádků,
  ztracené mezery u hranic komentářů). Skript je zviditelní po každém běhu konverze. Samotná konverze změněna
  nebyla.
- Revizní dokumenty pro redaktory (mimo repozitář) jsou v `../local/edition/text/input/docx/revision/`.
