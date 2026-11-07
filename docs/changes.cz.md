<!-- source-version: 2026-11-07T01:49:11 -->
# Změny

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
