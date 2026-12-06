#!/usr/bin/env bash
usage() {
  cat <<'USAGE'
Transfers Wikidata keys from the keyed range files into a newer TEI file (e.g. chapters 00-19).

Runs src/run/balbin-transfer-wikidata.xpl in MorganaXProc-IIIse with the project configuration
src/run/config.xml (Saxon 13). The keys are carried over via conversion tables of entity IDs; the transfers
are configured in src/data/wikidata-insertion.xml (elements bne:transfer). Same behaviour as
transfer-wikidata.ps1.

Usage: src/scripts/transfer-wikidata.sh [--insert] [transfer ...]

  transfer        id of a transfer to process, e.g. 00-19 (default: all transfers of the configuration)
  --insert        first re-insert the keys into the range files (insert-wikidata.sh)
  -h, --help, -?  show this help

The Morgana launcher can be overridden with MORGANA (default: morgana, the wrapper in ~/bin).

Examples:
  src/scripts/transfer-wikidata.sh
  src/scripts/transfer-wikidata.sh --insert 00-19
USAGE
}
insert=0
transfers=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help|'-?') usage; exit 0 ;;
    --insert) insert=1; shift ;;
    -*) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
    *) transfers+=("$1"); shift ;;
  esac
done
scripts="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || exit 1
if [ "$insert" -eq 1 ]; then
  "$scripts/insert-wikidata.sh" || exit $?
fi
options=()
[ ${#transfers[@]} -gt 0 ] && options+=("-option:transfers=${transfers[*]}")
run="$(cd "$scripts/../run" && pwd)" || exit 1
if command -v cygpath >/dev/null 2>&1; then run="$(cygpath -m "$run")"; fi
exec "${MORGANA:-morgana}" "-config=$run/config.xml" "$run/balbin-transfer-wikidata.xpl" "${options[@]}"
