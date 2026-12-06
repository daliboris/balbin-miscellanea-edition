#!/usr/bin/env bash
usage() {
  cat <<'USAGE'
Compares the text of a translation DOCX with the TEI converted from it.

Regression check of the DOCX -> TEI conversion (src/python/compare_docx_tei.py, Python standard library
only); see docs/conversion-check.md. Writes a Markdown report. Same behaviour as check-conversion.ps1.
Exit code: 0 = no text differences, 1 = differences found, other = error.

Usage: src/scripts/check-conversion.sh [docx] [tei] [output] [--whitespace]

  docx            translation DOCX; a relative path is relative to the current directory
                  (default: local/edition/text/input/docx/MM_II_00-19_po_korr_2026_1106.docx next to this
                  repository)
  tei             TEI converted from the DOCX; a relative path is relative to the current directory
                  (default: local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml next to this
                  repository)
  output          report in Markdown; a relative path is relative to the current directory
                  (default: _/debug/conversion-check.md in the repository)
  --whitespace    also report differences in whitespace
  -h, --help, -?  show this help

Examples:
  src/scripts/check-conversion.sh
  src/scripts/check-conversion.sh ../local/edition/text/input/docx/MM_II_00-19_po_korr_2026_1106_BL.docx --whitespace
USAGE
}
positional=()
extra=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help|'-?') usage; exit 0 ;;
    --whitespace) extra=(--whitespace); shift ;;
    -*) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
    *) positional+=("$1"); shift ;;
  esac
done
[ ${#positional[@]} -le 3 ] || { echo "too many arguments" >&2; usage >&2; exit 2; }
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)" || exit 1
edition="$(dirname "$repo")/local/edition"
DOCX="${positional[0]:-$edition/text/input/docx/MM_II_00-19_po_korr_2026_1106.docx}"
TEI="${positional[1]:-$edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml}"
OUT="${positional[2]:-$repo/_/debug/conversion-check.md}"
mkdir -p "$(dirname "$OUT")"
# python3 may be a non-working Microsoft Store stub on Windows: test it first
if python3 --version >/dev/null 2>&1; then PY=python3; else PY=python; fi
"$PY" -I "$repo/src/python/compare_docx_tei.py" "$DOCX" "$TEI" -o "$OUT" "${extra[@]}"
code=$?
echo "Report: $OUT"
exit $code
