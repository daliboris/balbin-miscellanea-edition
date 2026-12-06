<!-- source-version: 2026-12-06T22:13:14 -->
# Úskalí

- **Čísla poznámek v DOCX ≠ čísla poznámek v TEI.** Marginálie jsou v DOCX zapsány jako poznámky pod čarou
  začínající `Marg.:` (325 z 1016 v `MM_II_00-19_po_korr_2026_1106.docx`) a konverze některé poznámky rozdělí na
  marginálii a poznámku. Při komunikaci s redaktory používej čísla z DOCX (jak je zobrazuje Word). Křížové odkazy
  v poznámkách („srov. výše pozn. 87“) používají číslování starších dílčích DOCX a sloučenému souboru neodpovídají.
- **Čísla stran tisku** jsou v textu DOCX zapsána jako `[n]`; nečíslované úvodní strany jako `[1*]`, `[2*]`, …
  V současném DOCX chybí strana `[114]` (po `[113]` následuje `[115]`), proto v TEI chybí i `pb n="114"`.
- **Výstupní TEI obsahuje duplicitní `xml:id`** (`per.div-10.01.p-01.01`, tabulka dvora Karla IV.). Parsery,
  které shromažďují ID (lxml ve výchozím nastavení), soubor odmítnou; Pythonu `xml.etree` ani Saxonu to nevadí.
- **Word nedovoluje komentáře uvnitř poznámek pod čarou** (COM: „komentáře lze přidávat pouze do hlavní
  povídky“; značky komentářů zapsané do `footnotes.xml` Word ignoruje). Revizní komentáře k poznámce je nutné
  ukotvit na její značce v hlavním textu.
- **Word COM `Document.Revisions` počítá jen hlavní text:** sledované změny v poznámkách jsou
  v `Document.StoryRanges(2).Revisions` (2 = poznámky pod čarou). Kopie s tečkami MISC II/2 má v
  `Document.Revisions` 0 revizí, v poznámkách 63 (ověřeno 30. 11. 2026).
- **DOCX s překladem může obsahovat nepřijaté sledované změny** (Animadversiones, 6. 12. 2026: 32 vložení,
  12 odstranění od redakce). Odmítnutí *všech* změn v kopii s tečkami odmítne i tyto, proto `verify_texts.py`
  odmítá jen změny autora „Claude (kontrola)“; text ke čtení (`docx_text.txt`) ukazuje změny přijaté.
- **`pwsh -File script.ps1 -Stage a,b`** předá parametru `[string[]]` hodnotu `a,b` jako jeden řetězec (na rozdíl
  od volání skriptu z příkazové řádky PowerShellu); `revision.ps1` proto hodnoty dělí podle čárek.
- **Tečky v poznámkách a řadové číslovky:** v češtině tečka řadové číslovky zároveň končí větu, takže odebráním
  koncové tečky marginálie jako „Marg.: VII. Jindřich III.“ se poruší číslovka; `dots.py` takové tečky ponechává.
- **Odvozené soubory DOCX nedávej přímo do `text/input/docx`:** `balbin-conversion.xpl` vybírá vstupní soubory
  regulárními výrazy jako `^.*00-19(_.)?[^%\s]*\.*`, které by zachytily např. i `MM_II_00-19_…_revize.docx`.
  Revizní kopie jsou v podsložce `revision/`, kterou `p:directory-list` (výchozí `max-depth` 1) nečte.
- **Identifikátory entit (`@xml:id`) nejsou mezi konverzemi stabilní.** `bne:insert-wikidata-to-edition`
  páruje sloupec `ID` exportů z OpenRefine s `@xml:id` v TEI, klíče tedy lze vložit jen do toho souboru TEI, nad
  nímž anotace vznikla. Ověřeno 2026-11-28: žádný ze 420 identifikátorů exportů `-00-07-` se v současném
  `text/output/tei/…-00-07.xml` nevyskytuje (starší schéma `plc.05.06` oproti `plc.div-05.p-…`), ale 226 z nich se
  náhodou vyskytuje v `…-08-10.xml`; sloučený `…-00-19.xml` obsahuje jen 64 z 1135 identifikátorů kapitol 16–19.
  TEI, nad nímž byly anotovány kapitoly 00–07, se zachoval jen jako `text/publisher/tei/…-00-07.xml` (s klíči
  z dubna 2026), proto je zdrojem rozsahu `00-07` v `src/data/wikidata-insertion.xml`.
- **Duplicitní identifikátory entit v souborech po rozsazích:** `text/output/tei/…-16-19.xml` má 183
  identifikátorů entit, které se vyskytují vícekrát (např. `per.div-16.p-07.01` pro dvě různé osoby),
  `text/publisher/tei/…-00-07.xml` jeden (`per.01.01`: Aristotelés a Adolf Vratislav ze Šternberka); `…-08-15.xml`
  a `…-17-19.xml` žádný (ověřeno 2026-11-29). Starý krok dal každému prvku s daným ID klíč *posledního*
  odpovídajícího řádku, takže Adolf Vratislav dostal Aristotelovo `Q868`. `tei-insert-wikidata-keys.xsl` prvky
  rozliší podle textu (Originál), strany (Edice) a kontextu (Kontext); všech 687 řádků kapitol 16–19 je vyřešeno.
- **Rozsahy kapitol v názvech exportů se liší podle typu entit:** osoby a rody kapitol 16–19 jsou v souborech
  `*-16-19-*` a odpovídají `…-16-19.xml`; místa a instituce jsou v souborech `*-17-19-*` a všechny jejich
  identifikátory odpovídají jen `…-17-19.xml` (v `…-16-19.xml` 185 z 553). Proto jsou dva rozsahy `16-19`
  a `17-19`, které se překrývají v kapitolách XVII–XIX. `Balbin-rody-00-07-II_.json` je bajtově shodná kopie
  `Balbin-rody-00-07-II.json`; filtry končí `II\.json$`, a ten ji vynechá.
- **Filtr exportovaných souborů:** `^.*-00-07-.*-II\.json$` vynechá `Balbin-mista-00-07-II.json` (pomlčku před
  `II` už spotřebuje `-00-07-`); správně `^.*-00-07-.*II\.json$`.
- **`@xml:id` kapitol se liší mezi soubory po rozsazích a sloučeným souborem:** každý soubor po rozsazích čísluje
  oddíly kapitol od svého začátku (`…-08-15.xml`: `div.01` = kapitola VIII; `…-00-07.xml`: `div.01` = kapitola I),
  kdežto `…-00-19.xml` má `div.00` = kapitola I … `div.18` = kapitola XIX. Kapitoly je třeba párovat podle
  římské číslice na začátku `head`, ne podle `@xml:id`.
- **`Morgana -config=config.xml …` v PowerShellu** rozdělí argument u tečky (Morgana pak hledá `src/run/config`
  a pipeline `.xml`); je třeba ho uvést v uvozovkách: `Morgana "-config=config.xml" …` (ověřeno 2026-11-29).
- **Co `text/output/tei/…-00-19.xml` oproti souborům po rozsazích chybí** (zjištěno 2026-11-29 při přenosu
  klíčů): dedikace (`front` nemá žádný `div`; 5 klíčů z 00–07 nelze přenést) a označení některých entit, jejichž
  text tam stále je (např. dvakrát `Cromerus` v kapitole II, druhý výskyt `Švihovští` v kapitole VI). Takové
  klíče jsou uvedeny v `bne:keyed-unmatched` v `text/wikidata/reports/00-19.report.xml`; obnovit je lze jen
  novým označením entity.
- **Ani čísla odstavců nejsou stabilní:** v kapitolách VIII–XV má 00–19 o 6 odstavců méně než soubor po
  rozsazích (sloučené odstavce), takže část `p-NN` identifikátorů se od té chvíle posouvá; zarovnání odstavců
  podle textu funguje, porovnání jejich čísel ne. Odstavce uvnitř poznámek se nesmějí brát jako bloky (zarovnání
  se tím výrazně zhoršilo).
- **Lokální klíče (`balbin-<typ>-<slug>`) závisejí na jménech v OpenRefine a na pořadí řádků.** Slug vzniká ze
  sloupce `Wikidata` (nebo `Identifikátor`), takže přejmenování entity v OpenRefine změní její klíč; entity
  stejného typu se stejným slugem se číslují (`-2`, `-3`, …) v pořadí svého prvního řádku (rozsahy v pořadí
  `src/data/wikidata-insertion.xml`, soubory podle názvu), takže přidání nebo odebrání řádků je může přečíslovat.
  Soubory TEI s klíči a rejstříky proto vždy generovat společně. Řádky bez jakýchkoli doplňujících údajů (VIAF, …,
  Identifikátor) se nikdy neslučují, ani při stejném jménu (1291 řádků → 1252 klíčů, ověřeno 2026-11-29);
  slučuje se v OpenRefine (stejné doplňující údaje nebo sloupec `Identifikátor`). Řádky se stejným jménem, ale
  mírně odlišnými doplňujícími údaji zůstávají oddělené: „Zbyněk z Hazmburka (+1463)“ má tři klíče
  (`balbin-person-zbynek-z-hazmburka-1463`, `…-1463-2`, `…-1463-3`), protože se liší sloupec Literatura; koncové
  `1463` pochází ze jména, `-2`/`-3` je číslování.
- **Duplicitní `@xml:id` v rejstřících** se dostanou do `*.full.xml` (fáze `embed` je jen ohlásí):
  `wikidata-Q10857388` (Zbyněk Berka z Dubé) je dvakrát v `persons.xml` a `wikidata-Q339592` (Černčičtí
  z Kácova) je osoba i rod (ověřeno 2026-11-29). Duplicity pocházejí z exportů OpenRefine (stejná položka
  Wikidat ve dvou řádcích nebo dvou typech entit); před validací úplného dokumentu je třeba je opravit tam nebo
  v rejstřících.
- **Relativní cesty ve spouštěcích skriptech:** cesty předávané pipelině (`-option:…`, parametry skriptů jako
  `-DebugPath`, `-OutputDirectory`) vyhodnocuje pipelina vůči svému umístění (`src/run/`), ne vůči aktuální
  složce; cesty předávané spouštěčům v Pythonu jsou relativní k aktuální složce. Skripty proto nesmějí měnit
  složku (`cd`): změněná pracovní složka by potichu změnila význam cest zadaných uživatelem.
- **Cesty v konfiguracích `src/data/*.xml` jsou relativní k jejich `xml:base`** (`../../../local/edition/`);
  `base-uri(/*)` vrací tuto složku, ne soubor konfigurace (pro zprávy použijte
  `p:document-property(/, 'base-uri')`).
- **Výsledky `balbin-entities.xpl` se ručně archivují** do podsložek `entities/data` podle data
  (`2026-05-10`, …, `2026-09-13`), takže ve výchozí složce `entities-directory` pipeliny `local.open-refine.xpl`
  (`entities/data`) obvykle `persons.xml` atd. nejsou a pipelina skončí chybou `FODC0005`; zadejte složku
  správného běhu (`-option:entities-directory=../../../local/edition/entities/data/2026-09-13`).
- **Relativní URI předané šabloně jako parametr se vyhodnocuje vůči šabloně**, ne vůči pipelině:
  `open-refine-find-processed.xsl` volá `doc($wikidata-uri)`, takže dřívější hodnota
  `../../../../local/edition/…` byla relativní k `src/xslt/open-refine/`. Šablonám předávejte absolutní URI.
- **Skripty PowerShellu potřebují CRLF.** `.gitattributes` drží `.ps1`, `.cmd` a `.bat` v CRLF a `.sh` v LF,
  nástroje Write/Edit ale zapisují LF: `.ps1` po každé změně převeďte zpět na CRLF.
