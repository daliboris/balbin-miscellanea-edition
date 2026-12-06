#!/usr/bin/env bash
usage() {
  cat <<'USAGE'
Downloads the facsimiles (page images) listed in src/data/facsimiles.xml.

Runs src/run/balbin-facsimiles.xpl in MorganaXProc-IIIse with the project configuration src/run/config.xml
(Saxon 13). Every tei:graphic with @source in src/data/facsimiles.xml is downloaded from @source and stored
at @url, relative to the output directory. Same behaviour as facsimiles.ps1.
Replaces get-images-from-facsimiles.cmd (until 2026-12-06).

Usage: src/scripts/facsimiles.sh [--output-directory DIR] [--debug-path DIR]

  --output-directory DIR  directory the paths in tei:graphic/@url are relative to; a relative path is
                          relative to src/run/ (default: the default of the pipeline, ../../../local/edition)
  --debug-path DIR        directory for intermediate results, relative to src/run/, e.g. ../../_/debug
                          (default: none, no intermediate results)
  -h, --help, -?          show this help

The Morgana launcher can be overridden with MORGANA (default: morgana, the wrapper in ~/bin).

Examples:
  src/scripts/facsimiles.sh
  src/scripts/facsimiles.sh --debug-path ../../_/debug
USAGE
}
options=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help|'-?') usage; exit 0 ;;
    --output-directory)
      [ $# -ge 2 ] || { usage >&2; exit 2; }
      options+=("-option:output-directory=$2"); shift 2 ;;
    --debug-path)
      [ $# -ge 2 ] || { usage >&2; exit 2; }
      options+=("-option:debug-path=$2"); shift 2 ;;
    *) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done
run="$(cd "$(dirname "${BASH_SOURCE[0]}")/../run" && pwd)" || exit 1
if command -v cygpath >/dev/null 2>&1; then run="$(cygpath -m "$run")"; fi
exec "${MORGANA:-morgana}" "-config=$run/config.xml" "$run/balbin-facsimiles.xpl" "${options[@]}"
