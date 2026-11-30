#!/usr/bin/env bash
# Editors' review of a translation DOCX (see docs/revision.md).
# Stages: setup, text, dots, review, bib, verify; "all" = dots review bib verify.
#   setup  - create the Python venv (lxml) in _/revision-venv and install the Node package docx
#   text   - unpack the DOCX and dump its text with inlined footnotes (input for writing findings.py)
#   dots   - footnote periods as tracked changes -> <source>_tecky.docx
#   review - comments from findings.py -> <source>_revize.docx, overview -> <name>_prehled_revize.docx
#   bib    - table of cited literature from bib_spec.py -> <name>_citovana_literatura.docx
#   verify - check that the copies do not change the text of the translation
# Usage: revision.sh [-d docx] [-b book] [-o output-dir] [-w work-dir] [-f] [stage ...]
# Example: ./revision.sh -d '../../../local/edition/text/input/docx/MISC_II_2_pars I-IV_upr_MH_2026_1128_new_clean.docx' -b misc-ii-2 all
set -euo pipefail
cd "$(dirname "$0")"
DOCX=''; BOOK='misc-ii-2'; OUTPUT=''; WORK=''; FORCE=0
while getopts 'd:b:o:w:f' opt; do
  case $opt in
    d) DOCX=$OPTARG ;; b) BOOK=$OPTARG ;; o) OUTPUT=$OPTARG ;; w) WORK=$OPTARG ;; f) FORCE=1 ;;
    *) sed -n '2,11p' "$0"; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
STAGES=("${@:-all}")
[[ " ${STAGES[*]} " == *' all '* ]] && STAGES=("${STAGES[@]/all/}" dots review bib verify)
has() { [[ " ${STAGES[*]} " == *" $1 "* ]]; }

LIB="$(cd ../python/revision && pwd)"
if [ -d "$BOOK" ]; then BOOKDIR="$(cd "$BOOK" && pwd)"; else BOOKDIR="$LIB/books/$BOOK"; fi
VENV=../../_/revision-venv
if [ -x "$VENV/Scripts/python.exe" ]; then PY="$VENV/Scripts/python.exe"; else PY="$VENV/bin/python"; fi

if has setup; then
  if [ ! -x "$PY" ]; then
    # python3 may be a non-working Microsoft Store stub on Windows: test it first
    if python3 --version >/dev/null 2>&1; then SYSPY=python3; else SYSPY=python; fi
    "$SYSPY" -m venv "$VENV"
    if [ -x "$VENV/Scripts/python.exe" ]; then PY="$VENV/Scripts/python.exe"; else PY="$VENV/bin/python"; fi
  fi
  "$PY" -m pip install --quiet lxml
  (cd "$LIB" && npm install --silent)
  STAGES=("${STAGES[@]/setup/}")
  [ -z "${STAGES[*]// /}" ] && exit 0
fi
[ -n "$DOCX" ] || { echo 'Option -d <docx> is required.' >&2; exit 2; }
[ -x "$PY" ] || { echo "Python venv not found ($VENV); run the stage setup first." >&2; exit 2; }

NAME="$("$PY" -c 'import json,sys; print(json.load(open(sys.argv[1], encoding="utf-8"))["name"])' "$BOOKDIR/book.json")"
BASE="$(basename "$DOCX")"; BASE="${BASE%.docx}"
OUTPUT="${OUTPUT:-../../../local/edition/text/input/docx/revision/$NAME}"
WORK="${WORK:-../../_/revision/$BOOK}"
mkdir -p "$OUTPUT" "$WORK"
UNPACKED="$WORK/unpacked"

target() { if [ -e "$1" ] && [ "$FORCE" -eq 0 ]; then echo "$1 exists; use -f to overwrite." >&2; exit 1; fi; echo "$1"; }
copy_unpacked() { rm -rf "${WORK:?}/$1"; cp -r "$UNPACKED" "$WORK/$1"; echo "$WORK/$1"; }

"$PY" "$LIB/docx_zip.py" unpack "$DOCX" "$UNPACKED"
if has text; then
  "$PY" "$LIB/dump_text.py" "$UNPACKED" "$WORK/docx_text.txt"
  "$PY" "$LIB/rich_notes.py" "$UNPACKED" "$WORK/rich.json" "$WORK/notes_markup.txt"
  echo "Text for reading: $WORK/docx_text.txt, footnotes with italics: $WORK/notes_markup.txt"
fi
if has dots; then
  OUT="$(target "$OUTPUT/${BASE}_tecky.docx")"
  DIR="$(copy_unpacked dots)"
  "$PY" "$LIB/dots.py" "$BOOKDIR" "$DIR" "$WORK/dots_log.tsv"
  "$PY" "$LIB/docx_zip.py" pack "$DIR" "$DOCX" "$OUT"
fi
if has review; then
  OUT="$(target "$OUTPUT/${BASE}_revize.docx")"
  REPORT="$(target "$OUTPUT/${NAME}_prehled_revize.docx")"
  DIR="$(copy_unpacked annot)"
  "$PY" "$LIB/annotate.py" "$BOOKDIR" "$DIR" "$WORK/findings.json"
  "$PY" "$LIB/docx_zip.py" pack "$DIR" "$DOCX" "$OUT"
  "$PY" "$LIB/prep_report.py" "$BOOKDIR" "$UNPACKED" "$WORK/findings.json" "$WORK/report.json" "$WORK/dots_log.tsv"
  node "$LIB/report.js" "$BOOKDIR" "$WORK/report.json" "$REPORT"
fi
if has bib; then
  OUT="$(target "$OUTPUT/${NAME}_citovana_literatura.docx")"
  "$PY" "$LIB/rich_notes.py" "$UNPACKED" "$WORK/rich.json" "$WORK/notes_markup.txt"
  "$PY" "$LIB/bib_build.py" "$BOOKDIR" "$WORK/rich.json" "$WORK/bib_rows.json"
  node "$LIB/bib.js" "$BOOKDIR" "$WORK/bib_rows.json" "$OUT"
fi
if has verify; then
  "$PY" "$LIB/verify_texts.py" "$UNPACKED" "$WORK/annot" "$WORK/dots"
fi
echo "Output: $OUTPUT"
