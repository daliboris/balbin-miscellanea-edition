# Changes

## 2026-11-07 – DOCX → TEI conversion check

- **Request:** review the translation (preface and chapters I–XIX) and check whether some of the problems were
  caused by the DOCX → TEI conversion; keep the comparison as a repeatable test.
- **What:** added `src/python/compare_docx_tei.py` and the launchers `src/run/check-conversion.ps1` / `.sh`;
  described in `docs/conversion-check.md`.
- **Why:** the comparison of `MM_II_00-19_po_korr_2026_1106.docx` with its TEI showed losses in the conversion
  (missing front matter, dropped hyperlinks, a tripled note, a lost note, misplaced line breaks, lost spaces at
  comment boundaries). The script makes these visible after every conversion run. The conversion itself was
  not changed.
- The review documents for the editors (outside the repository) are in
  `../local/edition/text/input/docx/revision/`.
