#!/usr/bin/env bash
usage() {
  cat <<'EOF'
Converts the translation DOCX files of one range of chapters to TEI and derived formats.

Runs src/run/balbin-conversion.xpl in MorganaXProc-IIIse with the project configuration src/run/config.xml
(Saxon 13). The ranges of chapters (input files, output file names, subtitles) are configured in
src/data/conversion.xml; the results are written to local/edition/text/output next to this repository.
Same behaviour as conversion.ps1.

Usage: src/scripts/conversion.sh [--range ID] [--target-format FORMAT]... [--input-directory DIR]
                                 [--output-directory DIR] [--debug-path DIR]

  --range ID             id of the range of chapters from src/data/conversion.xml, e.g. 00-19 or 17-19
                         (default: the default of the pipeline, 00-19)
  --target-format FORMAT format to produce, repeatable: tei-publisher, jinn-tap, open-refine,
                         annotation (also writes plain text)
                         (default: the default of the pipeline, tei-publisher jinn-tap open-refine)
  --input-directory DIR  directory with the DOCX files, overriding the configuration; a relative path is
                         relative to src/run/ (default: input-directory of src/data/conversion.xml)
  --output-directory DIR output directory, overriding the configuration; a relative path is relative to
                         src/run/ (default: output-directory of src/data/conversion.xml)
  --debug-path DIR       directory for intermediate results, relative to src/run/
                         (default: the default of the pipeline, ../../_/debug, i.e. _/debug in the repository)
  -h, --help, -?         show this help

The Morgana launcher can be overridden with MORGANA (default: morgana, the wrapper in ~/bin).

Examples:
  src/scripts/conversion.sh
  src/scripts/conversion.sh --range 17-19 --target-format tei-publisher --target-format open-refine
EOF
}
options=()
formats=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help|'-?') usage; exit 0 ;;
    --range)
      [ $# -ge 2 ] || { usage >&2; exit 2; }
      options+=("-option:range=$2"); shift 2 ;;
    --target-format)
      [ $# -ge 2 ] || { usage >&2; exit 2; }
      case "$2" in
        tei-publisher|jinn-tap|open-refine|annotation) formats+=("'$2'") ;;
        *) echo "unknown format: $2" >&2; usage >&2; exit 2 ;;
      esac
      shift 2 ;;
    --input-directory|--output-directory|--debug-path)
      [ $# -ge 2 ] || { usage >&2; exit 2; }
      options+=("-option:${1#--}=$2"); shift 2 ;;
    *) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done
if [ ${#formats[@]} -gt 0 ]; then
  joined="$(IFS=,; echo "${formats[*]}")"
  options+=("-option:target-format=?($joined)")
fi
run="$(cd "$(dirname "${BASH_SOURCE[0]}")/../run" && pwd)" || exit 1
if command -v cygpath >/dev/null 2>&1; then run="$(cygpath -m "$run")"; fi
exec "${MORGANA:-morgana}" "-config=$run/config.xml" "$run/balbin-conversion.xpl" "${options[@]}"
