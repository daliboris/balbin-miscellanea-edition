#!/usr/bin/env bash
# Inserts Wikidata identifiers from the OpenRefine exports into the TEI edition, range by range
# (pipeline balbin-insert-wikidata.xpl, configuration ../data/wikidata-insertion.xml).
# Usage: insert-wikidata.sh [--debug] [range ...]     e.g. insert-wikidata.sh 16-19 17-19
# Without ranges all ranges of the configuration are processed.
# The Morgana launcher can be overridden with MORGANA (default: morgana, the wrapper in ~/bin).
set -u
cd "$(dirname "$0")"
OPTS=(-config=config.xml balbin-insert-wikidata.xpl)
if [ "${1:-}" = "--debug" ]; then
  OPTS+=(-option:debug-path=../../_/debug/insert-wikidata)
  shift
fi
[ $# -gt 0 ] && OPTS+=("-option:ranges=$*")
"${MORGANA:-morgana}" "${OPTS[@]}"
