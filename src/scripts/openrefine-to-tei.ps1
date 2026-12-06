<#
.SYNOPSIS
Processes the OpenRefine exports: Wikidata records, TEI registers, registers embedded in the texts.

.DESCRIPTION
Runs src/run/balbin-openrefine-to-tei.xpl in MorganaXProc-IIIse with the project configuration
src/run/config.xml (Saxon 13): downloads the Wikidata records, builds the TEI registers (incl. entities
without a Wikidata record, configuration src/data/wikidata-insertion.xml), embeds them into the keyed texts
of the transfers (*.full.xml) and merges the exports. The stages always run in the order download, convert,
embed, merge. Same behaviour as openrefine-to-tei.sh.

.PARAMETER Stages
Stages to run: download, convert, embed, merge (default: all).

.PARAMETER Cached
Reuses the TEI entities converted earlier (force-conversion=false).

.PARAMETER DebugOutput
Stores intermediate results in _/debug/openrefine-to-tei of the repository.

.PARAMETER Help
Shows this help (parameters and examples); -? shows a short overview.

.EXAMPLE
src/scripts/openrefine-to-tei.ps1
Runs all stages.

.EXAMPLE
src/scripts/openrefine-to-tei.ps1 -Stages convert,embed -Cached
Rebuilds the registers from the entities converted earlier and embeds them into the texts.
#>
[CmdletBinding()]
param(
    [ValidateSet('download', 'convert', 'embed', 'merge')]
    [string[]]$Stages = @(),
    [switch]$Cached,
    [switch]$DebugOutput,
    [switch]$Help
)
if ($Help) { Get-Help $PSCommandPath -Detailed | Out-String; exit 0 }
$ErrorActionPreference = 'Stop'

$run = Join-Path (Split-Path $PSScriptRoot -Parent) 'run'
$options = @("-config=$(Join-Path $run 'config.xml')", (Join-Path $run 'balbin-openrefine-to-tei.xpl'))
if ($Stages.Count -gt 0) { $options += "-option:stages=$($Stages -join ' ')" }
if ($Cached) { $options += '-option:force-conversion=false' }
# relative to the pipeline in src/run
if ($DebugOutput) { $options += '-option:debug-path=../../_/debug/openrefine-to-tei' }
Morgana @options
exit $LASTEXITCODE
