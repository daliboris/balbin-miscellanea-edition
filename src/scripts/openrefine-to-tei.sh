#!/usr/bin/env bash
usage() {
  cat <<'USAGE'
Processes the OpenRefine exports: Wikidata records, TEI registers, registers embedded in the texts.

Runs src/run/balbin-openrefine-to-tei.xpl in MorganaXProc-IIIse with the project configuration
src/run/config.xml (Saxon 13): downloads the Wikidata records, builds the TEI registers (incl. entities
without a Wikidata record, configuration src/data/wikidata-insertion.xml), embeds them into the keyed texts
of the transfers (*.full.xml) and merges the exports. The stages always run in the order download, convert,
embed, merge. Same behaviour as openrefine-to-tei.ps1.

Usage: src/scripts/openrefine-to-tei.sh [--cached] [--debug] [stage ...]

  stage           stage to run: download, convert, embed, merge (default: all)
  --cached        reuse the TEI entities converted earlier (force-conversion=false)
  --debug         store intermediate results in _/debug/openrefine-to-tei of the repository
  -h, --help, -?  show this help

The Morgana launcher can be overridden with MORGANA (default: morgana, the wrapper in ~/bin).

Examples:
  src/scripts/openrefine-to-tei.sh
  src/scripts/openrefine-to-tei.sh --cached convert embed
USAGE
}
options=()
stages=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help|'-?') usage; exit 0 ;;
    --cached) options+=(-option:force-conversion=false); shift ;;
    # relative to the pipeline in src/run
    --debug) options+=(-option:debug-path=../../_/debug/openrefine-to-tei); shift ;;
    download|convert|embed|merge) stages+=("$1"); shift ;;
    *) echo "unknown argument: $1 (stages: download, convert, embed, merge)" >&2; usage >&2; exit 2 ;;
  esac
done
[ ${#stages[@]} -gt 0 ] && options+=("-option:stages=${stages[*]}")
run="$(cd "$(dirname "${BASH_SOURCE[0]}")/../run" && pwd)" || exit 1
if command -v cygpath >/dev/null 2>&1; then run="$(cygpath -m "$run")"; fi
exec "${MORGANA:-morgana}" "-config=$run/config.xml" "$run/balbin-openrefine-to-tei.xpl" "${options[@]}"
