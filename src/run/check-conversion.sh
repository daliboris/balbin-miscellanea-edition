#!/usr/bin/env bash
# Compares the text of a translation DOCX with the TEI converted from it
# (regression test of the DOCX -> TEI conversion). See docs/conversion-check.md.
# Usage: check-conversion.sh [docx] [tei] [output] [--whitespace]
# Exit code: 0 = no text differences, 1 = differences found.
set -u
cd "$(dirname "$0")"
DOCX="${1:-../../../local/edition/text/input/docx/MM_II_00-19_po_korr_2026_1106.docx}"
TEI="${2:-../../../local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml}"
OUT="${3:-../../_/debug/conversion-check.md}"
EXTRA=()
[ "${4:-}" = "--whitespace" ] && EXTRA=(--whitespace)
mkdir -p "$(dirname "$OUT")"
# python3 may be a non-working Microsoft Store stub on Windows: test it first
if python3 --version >/dev/null 2>&1; then PY=python3; else PY=python; fi
"$PY" -I ../python/compare_docx_tei.py "$DOCX" "$TEI" -o "$OUT" "${EXTRA[@]}"
code=$?
echo "Report: $OUT"
exit $code
