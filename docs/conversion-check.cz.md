<!-- source-version: 2026-12-06T14:23:47 -->
# Kontrola konverze DOCX → TEI

`src/python/compare_docx_tei.py` porovnává znění DOCX s překladem a TEI, které z něj vytvoří
`balbin-conversion.xpl` (`bcl:translation-xml-to-tei`). Jde o regresní test konverze: každé slovo, které cestou
z Wordu do TEI přibude, zmizí nebo se změní, se vypíše s umístěním, podle kterého ho redaktoři najdou ve Wordu.

Stačí standardní knihovna Pythonu (vyzkoušeno s Pythonem 3.14).

## Spuštění

Z libovolné složky (PowerShell; příklady se spouštějí ze složky repozitáře):

```powershell
src/scripts/check-conversion.ps1
src/scripts/check-conversion.ps1 -Docx <soubor.docx> -Tei <soubor.xml> -Output <report.md> -Whitespace
```

Git Bash / Linux: `src/scripts/check-conversion.sh [docx] [tei] [výstup] [--whitespace]`. Relativní cesty jsou
relativní k aktuální složce; `-Help` / `--help` vypíše všechny parametry.

Výchozí hodnoty: `local/edition/text/input/docx/MM_II_00-19_po_korr_2026_1106.docx` a
`local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml` vedle tohoto repozitáře, report
`_/debug/conversion-check.md` v repozitáři (ignorováno gitem). Návratový kód 0 = žádné textové rozdíly, 1 = rozdíly
nalezeny.

## Co se porovnává

- **Hlavní text** po slovech: odstavce těla DOCX × TEI `p`, `head`, `titlePart`, `quote` a `cit/bibl` mimo
  poznámky. Ignorují se značky stran `[n]`, odkazy na poznámky, `pb` a komentáře Wordu (`app`). `supplied` se
  vypisuje v hranatých závorkách, jak je napsáno v DOCX; `lb` a `w:br` jako `/`.
- **Poznámky** po odstavcích: odstavce poznámek pod čarou v DOCX (včetně marginálií `Marg.:`) × TEI `note/p`
  a `note[@place='margin']` (s předponou `Marg.: `). Poznámky se zarovnávají jako posloupnosti, takže ztracená
  nebo rozdělená poznámka se objeví jako „only in DOCX“ / „only in TEI“.
- Rozdíly v poznámkách pouze v mezerách (pevná mezera → mezera, zdvojené mezery) se počítají; `--whitespace`
  je vypíše.
- Revize: vložený text se počítá, odstraněný (`w:del`) ne – tj. stav po přijetí změn.

## Umístění v reportu

- `page` – poslední značka `[n]` před daným místem v DOCX (`[1*]` atd. pro nečíslované úvodní strany);
- `after note` / `note` – číslo poznámky pod čarou v DOCX v pořadí odkazů, jak ho zobrazuje Word. Marginálie jsou
  v DOCX poznámkami pod čarou, proto se čísla liší od číslování poznámek v TEI.

## Známé rozdíly (stav 7. 11. 2026, `MM_II_00-19_po_korr_2026_1106.docx`)

1. V TEI chybí úvodní část před I. kapitolou (titulní odstavec, motto, věnování Adolfu Vratislavovi ze
   Šternberka, strany `[1*]`–`[3*]`).
2. Hypertextové odkazy v poznámkách se ztrácejí (20 poznámek); zbytek vypadá jako useknuté poznámky
   („online:“, „(; Okolski“, pomlčka na konci) a vznikají zdvojené mezery.
3. Poznámka s Mameranem (DOCX pozn. 404) má v TEI text třikrát.
4. Poznámka 483 v DOCX („Následující český text je transliterován.“) chybí; dvě marginálie v jedné poznámce
   („Lupáč.“, „Veleslavín.“) se slijí bez mezery.
5. Zalomení řádků (`w:br`) ve veršovaných citátech skončí na špatném místě („končin,za“, „přátele,také“).
6. Mezery u hranic komentářů Wordu se ztrácejí („zejménati“, „(provinciarum)a“).
7. Pevné mezery se nahrazují obyčejnými.
