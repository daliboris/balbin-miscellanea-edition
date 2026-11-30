#!/usr/bin/env bash
# Processes the OpenRefine exports: downloads the Wikidata records, builds the TEI registers (incl. entities
# without a Wikidata record, configuration ../data/wikidata-insertion.xml), embeds them into the keyed
# texts of the transfers (*.full.xml) and merges the exports
# (pipeline balbin-openrefine-to-tei.xpl).
# Usage: openrefine-to-tei.sh [--cached] [--debug] [stage ...]     e.g. openrefine-to-tei.sh convert
# Stages: download, convert, embed, merge; without stages all run (always in this order).
# --cached reuses the TEI entities converted earlier (force-conversion=false).
# The Morgana launcher can be overridden with MORGANA (default: morgana, the wrapper in ~/bin).
set -u
cd "$(dirname "$0")"
OPTS=(-config=config.xml balbin-openrefine-to-tei.xpl)
while [ $# -gt 0 ]; do
  case "$1" in
    --cached) OPTS+=(-option:force-conversion=false); shift ;;
    --debug) OPTS+=(-option:debug-path=../../_/debug/openrefine-to-tei); shift ;;
    *) break ;;
  esac
done
for stage in "$@"; do
  case "$stage" in
    download|convert|embed|merge) ;;
    *) echo "Unknown stage: $stage (use download, convert, embed, merge)" >&2; exit 2 ;;
  esac
done
[ $# -gt 0 ] && OPTS+=("-option:stages=$*")
"${MORGANA:-morgana}" "${OPTS[@]}"
