<#
.SYNOPSIS
Converts the translation DOCX files of one range of chapters to TEI and derived formats.

.DESCRIPTION
Runs src/run/balbin-conversion.xpl in MorganaXProc-IIIse with the project configuration src/run/config.xml
(Saxon 13). The ranges of chapters (input files, output file names, subtitles) are configured in
src/data/conversion.xml; the results are written to local/edition/text/output next to this repository.
Same behaviour as conversion.sh.

.PARAMETER Range
Id of the range of chapters from src/data/conversion.xml, e.g. 00-19 or 17-19
(default: the default of the pipeline, 00-19).

.PARAMETER TargetFormat
Formats to produce: tei-publisher, jinn-tap, open-refine, annotation (also writes plain text)
(default: the default of the pipeline, tei-publisher jinn-tap open-refine).

.PARAMETER InputDirectory
Directory with the DOCX files, overriding the configuration; a relative path is relative to src/run/
(default: input-directory of src/data/conversion.xml).

.PARAMETER OutputDirectory
Output directory, overriding the configuration; a relative path is relative to src/run/
(default: output-directory of src/data/conversion.xml).

.PARAMETER DebugPath
Directory for intermediate results, relative to src/run/ (default: the default of the pipeline,
../../_/debug, i.e. _/debug in the repository).

.PARAMETER Help
Shows this help (parameters and examples); -? shows a short overview.

.EXAMPLE
src/scripts/conversion.ps1
Converts the range 00-19 to the default formats.

.EXAMPLE
src/scripts/conversion.ps1 -Range 17-19 -TargetFormat tei-publisher,open-refine
Converts the chapters 17-19 to TEI for TEI Publisher and to data for OpenRefine.
#>
[CmdletBinding()]
param(
    [string]$Range = '',
    [ValidateSet('tei-publisher', 'jinn-tap', 'open-refine', 'annotation')]
    [string[]]$TargetFormat = @(),
    [string]$InputDirectory = '',
    [string]$OutputDirectory = '',
    [string]$DebugPath = '',
    [switch]$Help
)
if ($Help) { Get-Help $PSCommandPath -Detailed | Out-String; exit 0 }
$ErrorActionPreference = 'Stop'

$run = Join-Path (Split-Path $PSScriptRoot -Parent) 'run'
$options = @("-config=$(Join-Path $run 'config.xml')", (Join-Path $run 'balbin-conversion.xpl'))
if ($Range) { $options += "-option:range=$Range" }
if ($TargetFormat.Count -gt 0) {
    $options += "-option:target-format=?($(($TargetFormat | ForEach-Object { "'$_'" }) -join ','))"
}
if ($InputDirectory) { $options += "-option:input-directory=$InputDirectory" }
if ($OutputDirectory) { $options += "-option:output-directory=$OutputDirectory" }
if ($DebugPath) { $options += "-option:debug-path=$DebugPath" }
Morgana @options
exit $LASTEXITCODE
