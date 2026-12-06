<!-- source-version: 2026-12-06T14:23:55 -->
# Redakční kontrola překladu (korektury)

Nástroje pro kontrolu DOCX s překladem před konverzí: z celého přečteného textu vzniknou nálezy (pravopis,
gramatika, typografie, jednotnost poznámek, věcné pochybnosti) a z nich dokumenty pro redaktory. Samotný text
překladu se nikdy nemění: výstupy jsou kopie s komentáři Wordu nebo se sledovanými změnami a samostatné přehledové
dokumenty. Použito pro Liber I, kapitoly 00–19 (listopad 2026, výstupy v `revision/MM_II/`), Liber II, části I–IV
(`revision/MISC_II_2/`, 30. 11. 2026) a *Animadversiones ad clypeos* (kniha `animadversiones`,
`revision/Animadversiones/`, 6. 12. 2026).

## Výstupy

Všechny jdou do `../local/edition/text/input/docx/revision/<name>/` (`name` z `book.json`); podsložku konverze
nečte (viz `docs/gotchas.md`).

| Soubor | Obsah |
|---|---|
| `<zdroj>_revize.docx` | kopie překladu s komentářem ke každému nálezu, autor „Claude (kontrola)“; text beze změny |
| `<name>_prehled_revize.docx` | přehled: souhrn, systémové nejednotnosti, místa k ověření, nálezy po částech, žlutá zvýraznění, změny teček v poznámkách |
| `<zdroj>_tecky.docx` | kopie s tečkami v poznámkách jako sledovanými změnami (pravidla 2. kola, viz níže) |
| `<name>_citovana_literatura.docx` | tabulka: poznámka – bibliografický údaj jako v DOCX – sjednocená podoba, změny žlutě |

Word nedovoluje komentáře uvnitř poznámek pod čarou: nálezy v poznámce jsou ukotveny u jejího odkazu v hlavním
textu a komentář začíná „Pozn. n, úsek „…“:“.

## Postup pro novou knihu

Skripty se spouštějí z libovolné složky (příklady ze složky repozitáře); relativní cesty jsou relativní k aktuální
složce, `-Help` / `--help` vypíše všechny parametry.

1. Jednou `src/scripts/revision.ps1 -Stage setup` (Python venv s `lxml` v `_/revision-venv`, balíček Node `docx`
   v `src/python/revision/node_modules`; potřebuje Python 3 a Node.js).
2. Vytvořit `src/python/revision/books/<kniha>/` s `book.json` (zkopírovat `misc-ii-2` a upravit). Data knihy
   obsahují nálezy, které jsou interní pro redakci: `books/` je ignorovaná gitem a nesmí se commitovat.
3. `src/scripts/revision.ps1 -Docx <soubor.docx> -Book <kniha> -Stage text` zapíše `_/revision/<kniha>/docx_text.txt`
   (hlavní text s vloženými poznámkami `⟦n: …⟧`, značky stran `[n]`) a `notes_markup.txt` (poznámky s kurzívou jako
   `*…*`).
4. Přečíst celý text a napsat `findings.py`: seznam `F` položek `(kategorie, kotva, problém, oprava[, dict(occ=N)])`.
   Kotva je doslovný úsek textu DOCX, který se musí vyskytovat právě jednou (jinak se uvede `occ`, pořadí výskytu);
   kategorie jsou v `CATS`. Napsat `bib_spec.py`: `MANUAL` = `(poznámka, původní text, opravené znění s *kurzívou*
   nebo None)`. Doplnit systémové oddíly `book.json` (počty variant apod.).
5. `src/scripts/revision.ps1 -Docx <soubor.docx> -Book <kniha> -Stage all` (= `dots review bib verify`). Existující výstupy
   se bez `-Force` nepřepíšou.
6. Zkontrolovat výstupy ve Wordu; `verify` hlásí, zda kopie zachovávají text překladu.

Bash: `src/scripts/revision.sh -d <soubor.docx> -b <kniha> [-o adresář] [-w adresář] [-f] text all`.

### `book.json`

- `name`, `source`, `date`, `title`, `title_markup` – názvy výstupů a nadpisy.
- `parts_start`, `parts` – seskupení nálezů: odstavec hlavního textu, který odpovídá regulárnímu výrazu, zahajuje
  pojmenovanou část.
- `dots_exclude` – poznámky, kterých se pravidla pro tečky nemají dotknout (číslo → důvod uvedený v přehledu).
- `report` – text 2. kapitoly přehledu (tabulka jmen, tituly, tabulka návěští, aparát, typografie, struktura);
  `{marg}` = počet marginálií, `{bib_file}` = název tabulky literatury.
- `bib` – úvod a odrážky zásad v tabulce literatury, které se týkají jen dané knihy.

## Pravidla

- Vokalizace předložek (v/ve, z/ze, k/ke) se nekontroluje (rozhodnutí redakce, listopad 2026).
- Tečky v poznámkách (2. kolo): úsek trvá od návěští (`Pozn.`, `Cit.`, `Marg.`, i uprostřed odstavce) do dalšího.
  Úseky `Pozn.`/`Cit.` dostanou koncovou tečku, pokud nekončí jinou interpunkcí; úsekům `Marg.` se koncová tečka
  odebere. Tečka, která patří k řadové číslovce nebo zkratce, zůstává („Marg.: VII. Jindřich III.“), stejně jako
  poznámky bez návěští; obojí je vypsáno v přehledu.
- Bibliografie: Autor, *Titul*, díl, místo rok, strany; jméno autora v přirozeném pořadí; latinští autoři
  v latinské, řečtí v české podobě; místa v antických dílech arabskými číslicemi; kurzívou jen tituly; Balbínova
  *Miscellanea* jako dekáda/kniha (I/X). Zásady jsou vytištěny přímo v tabulce (`bib.js`).

## Skripty (`src/python/revision/`)

| Skript | Účel |
|---|---|
| `docx_zip.py` | rozbalení / zabalení DOCX (zachová pořadí původního archivu) |
| `docxmodel.py` | model hlavního textu a poznámek po bězích: zobrazená čísla poznámek, značky stran, hledání textu |
| `dump_text.py`, `rich_notes.py` | text ke čtení; poznámky s kurzívou |
| `annotate.py` | komentáře z `findings.py` do kopie; místa nálezů jako JSON |
| `prep_report.py`, `report.js` | data a DOCX přehledu |
| `dots.py` | tečky v poznámkách jako sledované změny |
| `bib_build.py`, `bib.js` | tabulka literatury |
| `verify_texts.py` | kopie s komentáři má stejný text; kopie s tečkami se po odmítnutí vlastních změn shoduje s originálem a po přijetí se liší jen tečkami (sledované změny, které už jsou v originálu, se berou jako přijaté) |

Mezivýsledky jsou v `_/revision/<kniha>/` (ignorováno gitem).
