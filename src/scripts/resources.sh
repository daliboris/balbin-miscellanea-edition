#!/usr/bin/env bash
usage() {
  cat <<'USAGE'
Converts the tables of entities (persons, places, noble houses) to TEI and adds the Wikidata records.

Runs src/run/balbin-resources.xpl in MorganaXProc-IIIse with the project configuration src/run/config.xml
(Saxon 13). The TSV files osoby*, mista*, rody* of the input directory are converted to TEI lists of
entities; entities with a Wikidata identifier get the record from Wikidata. Same behaviour as resources.ps1.
Replaces get-images-from-iiif.cmd (until 2026-12-06), which despite its name ran this pipeline.

Usage: src/scripts/resources.sh [--input-directory DIR] [--output-directory DIR] [--debug-path DIR]

  --input-directory DIR   directory with the TSV files, relative to src/run/
                          (default: the default of the pipeline, ../../../resources/data-to-import/2025-11-10)
  --output-directory DIR  output directory, relative to src/run/
                          (default: the default of the pipeline, ../../../resources/entities/tei)
  --debug-path DIR        directory for intermediate results, relative to src/run/
                          (default: the default of the pipeline, ../../../_/debug/resources)
  -h, --help, -?          show this help

The Morgana launcher can be overridden with MORGANA (default: morgana, the wrapper in ~/bin).

Examples:
  src/scripts/resources.sh
  src/scripts/resources.sh --input-directory ../../../resources/data-to-import/2026-01-15
USAGE
}
options=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help|'-?') usage; exit 0 ;;
    --input-directory|--output-directory|--debug-path)
      [ $# -ge 2 ] || { usage >&2; exit 2; }
      options+=("-option:${1#--}=$2"); shift 2 ;;
    *) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done
run="$(cd "$(dirname "${BASH_SOURCE[0]}")/../run" && pwd)" || exit 1
if command -v cygpath >/dev/null 2>&1; then run="$(cygpath -m "$run")"; fi
exec "${MORGANA:-morgana}" "-config=$run/config.xml" "$run/balbin-resources.xpl" "${options[@]}"
