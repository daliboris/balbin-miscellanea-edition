<#
.SYNOPSIS
Converts the tables of entities (persons, places, noble houses) to TEI and adds the Wikidata records.

.DESCRIPTION
Runs src/run/balbin-resources.xpl in MorganaXProc-IIIse with the project configuration src/run/config.xml
(Saxon 13). The TSV files osoby*, mista*, rody* of the input directory are converted to TEI lists of
entities; entities with a Wikidata identifier get the record from Wikidata. Same behaviour as resources.sh.
Replaces get-images-from-iiif.cmd (until 2026-12-06), which despite its name ran this pipeline.

.PARAMETER InputDirectory
Directory with the TSV files, relative to src/run/
(default: the default of the pipeline, ../../../resources/data-to-import/2025-11-10).

.PARAMETER OutputDirectory
Output directory, relative to src/run/
(default: the default of the pipeline, ../../../resources/entities/tei).

.PARAMETER DebugPath
Directory for intermediate results, relative to src/run/
(default: the default of the pipeline, ../../../_/debug/resources).

.PARAMETER Help
Shows this help (parameters and examples); -? shows a short overview.

.EXAMPLE
src/scripts/resources.ps1
Converts the tables of the default input directory.

.EXAMPLE
src/scripts/resources.ps1 -InputDirectory ../../../resources/data-to-import/2026-01-15
Converts the tables of another export.
#>
[CmdletBinding()]
param(
    [string]$InputDirectory = '',
    [string]$OutputDirectory = '',
    [string]$DebugPath = '',
    [switch]$Help
)
if ($Help) { Get-Help $PSCommandPath -Detailed | Out-String; exit 0 }
$ErrorActionPreference = 'Stop'

$run = Join-Path (Split-Path $PSScriptRoot -Parent) 'run'
$options = @("-config=$(Join-Path $run 'config.xml')", (Join-Path $run 'balbin-resources.xpl'))
if ($InputDirectory) { $options += "-option:input-directory=$InputDirectory" }
if ($OutputDirectory) { $options += "-option:output-directory=$OutputDirectory" }
if ($DebugPath) { $options += "-option:debug-path=$DebugPath" }
Morgana @options
exit $LASTEXITCODE
