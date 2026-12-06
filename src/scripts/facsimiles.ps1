<#
.SYNOPSIS
Downloads the facsimiles (page images) listed in src/data/facsimiles.xml.

.DESCRIPTION
Runs src/run/balbin-facsimiles.xpl in MorganaXProc-IIIse with the project configuration src/run/config.xml
(Saxon 13). Every tei:graphic with @source in src/data/facsimiles.xml is downloaded from @source and stored
at @url, relative to the output directory. Same behaviour as facsimiles.sh.
Replaces get-images-from-facsimiles.cmd (until 2026-12-06).

.PARAMETER OutputDirectory
Directory the paths in tei:graphic/@url are relative to; a relative path is relative to src/run/
(default: the default of the pipeline, ../../../local/edition).

.PARAMETER DebugPath
Directory for intermediate results, relative to src/run/, e.g. ../../_/debug
(default: none, no intermediate results).

.PARAMETER Help
Shows this help (parameters and examples); -? shows a short overview.

.EXAMPLE
src/scripts/facsimiles.ps1
Downloads the facsimiles into local/edition next to this repository.

.EXAMPLE
src/scripts/facsimiles.ps1 -DebugPath ../../_/debug
Also stores intermediate results in _/debug of the repository.
#>
[CmdletBinding()]
param(
    [string]$OutputDirectory = '',
    [string]$DebugPath = '',
    [switch]$Help
)
if ($Help) { Get-Help $PSCommandPath -Detailed | Out-String; exit 0 }
$ErrorActionPreference = 'Stop'

$run = Join-Path (Split-Path $PSScriptRoot -Parent) 'run'
$options = @("-config=$(Join-Path $run 'config.xml')", (Join-Path $run 'balbin-facsimiles.xpl'))
if ($OutputDirectory) { $options += "-option:output-directory=$OutputDirectory" }
if ($DebugPath) { $options += "-option:debug-path=$DebugPath" }
Morgana @options
exit $LASTEXITCODE
