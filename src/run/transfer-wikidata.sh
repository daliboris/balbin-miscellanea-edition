#!/usr/bin/env bash
# Transfers Wikidata keys from the keyed range files into a newer TEI file (e.g. chapters 00-19)
# via conversion tables of entity IDs (pipeline balbin-transfer-wikidata.xpl,
# configuration ../data/wikidata-insertion.xml, elements bne:transfer).
# Usage: transfer-wikidata.sh [--insert] [transfer ...]     e.g. transfer-wikidata.sh 00-19
# --insert first re-inserts the keys into the range files (insert-wikidata.sh).
# The Morgana launcher can be overridden with MORGANA (default: morgana, the wrapper in ~/bin).
set -u
cd "$(dirname "$0")"
if [ "${1:-}" = "--insert" ]; then
  ./insert-wikidata.sh || exit $?
  shift
fi
OPTS=(-config=config.xml balbin-transfer-wikidata.xpl)
[ $# -gt 0 ] && OPTS+=("-option:transfers=$*")
"${MORGANA:-morgana}" "${OPTS[@]}"
