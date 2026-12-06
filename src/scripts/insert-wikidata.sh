#!/usr/bin/env bash
usage() {
  cat <<'USAGE'
Inserts Wikidata identifiers from the OpenRefine exports into the TEI edition, range by range.

Runs src/run/balbin-insert-wikidata.xpl in MorganaXProc-IIIse with the project configuration
src/run/config.xml (Saxon 13). The ranges, input and output files are configured in
src/data/wikidata-insertion.xml (elements bne:range). Same behaviour as insert-wikidata.ps1.

Usage: src/scripts/insert-wikidata.sh [--debug] [range ...]

  range           id of a range to process, e.g. 16-19 (default: all ranges of the configuration)
  --debug         store intermediate results in _/debug/insert-wikidata of the repository
  -h, --help, -?  show this help

The Morgana launcher can be overridden with MORGANA (default: morgana, the wrapper in ~/bin).

Examples:
  src/scripts/insert-wikidata.sh
  src/scripts/insert-wikidata.sh --debug 16-19 17-19
USAGE
}
options=()
ranges=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help|'-?') usage; exit 0 ;;
    # relative to the pipeline in src/run
    --debug) options+=(-option:debug-path=../../_/debug/insert-wikidata); shift ;;
    -*) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
    *) ranges+=("$1"); shift ;;
  esac
done
[ ${#ranges[@]} -gt 0 ] && options+=("-option:ranges=${ranges[*]}")
run="$(cd "$(dirname "${BASH_SOURCE[0]}")/../run" && pwd)" || exit 1
if command -v cygpath >/dev/null 2>&1; then run="$(cygpath -m "$run")"; fi
exec "${MORGANA:-morgana}" "-config=$run/config.xml" "$run/balbin-insert-wikidata.xpl" "${options[@]}"
