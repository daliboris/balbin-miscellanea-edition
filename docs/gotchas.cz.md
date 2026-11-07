<!-- source-version: 2026-11-07T01:49:11 -->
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
- **Odvozené soubory DOCX nedávej přímo do `text/input/docx`:** `balbin-conversion.xpl` vybírá vstupní soubory
  regulárními výrazy jako `^.*00-19(_.)?[^%\s]*\.*`, které by zachytily např. i `MM_II_00-19_…_revize.docx`.
  Revizní kopie jsou v podsložce `revision/`, kterou `p:directory-list` (výchozí `max-depth` 1) nečte.
