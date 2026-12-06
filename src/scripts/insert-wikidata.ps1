<#
.SYNOPSIS
Inserts Wikidata identifiers from the OpenRefine exports into the TEI edition, range by range.

.DESCRIPTION
Runs src/run/balbin-insert-wikidata.xpl in MorganaXProc-IIIse with the project configuration
src/run/config.xml (Saxon 13). The ranges, input and output files are configured in
src/data/wikidata-insertion.xml (elements bne:range). Same behaviour as insert-wikidata.sh.

.PARAMETER Ranges
Ids of the ranges to process, e.g. '16-19','17-19' (default: all ranges of the configuration).

.PARAMETER DebugOutput
Stores intermediate results in _/debug/insert-wikidata of the repository.

.PARAMETER Help
Shows this help (parameters and examples); -? shows a short overview.

.EXAMPLE
src/scripts/insert-wikidata.ps1
Processes all ranges of the configuration.

.EXAMPLE
src/scripts/insert-wikidata.ps1 -Ranges '16-19','17-19' -DebugOutput
Processes two ranges and keeps the intermediate results.
#>
[CmdletBinding()]
param(
    [string[]]$Ranges = @(),
    [switch]$DebugOutput,
    [switch]$Help
)
if ($Help) { Get-Help $PSCommandPath -Detailed | Out-String; exit 0 }
$ErrorActionPreference = 'Stop'

$run = Join-Path (Split-Path $PSScriptRoot -Parent) 'run'
$options = @("-config=$(Join-Path $run 'config.xml')", (Join-Path $run 'balbin-insert-wikidata.xpl'))
if ($Ranges.Count -gt 0) { $options += "-option:ranges=$($Ranges -join ' ')" }
# relative to the pipeline in src/run
if ($DebugOutput) { $options += '-option:debug-path=../../_/debug/insert-wikidata' }
Morgana @options
exit $LASTEXITCODE
