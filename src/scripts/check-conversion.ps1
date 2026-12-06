<#
.SYNOPSIS
Compares the text of a translation DOCX with the TEI converted from it.

.DESCRIPTION
Regression check of the DOCX -> TEI conversion (src/python/compare_docx_tei.py, Python standard library
only); see docs/conversion-check.md. Writes a Markdown report. Same behaviour as check-conversion.sh.
Exit code: 0 = no text differences, 1 = differences found, other = error.

.PARAMETER Docx
Translation DOCX; a relative path is relative to the current directory
(default: local/edition/text/input/docx/MM_II_00-19_po_korr_2026_1106.docx next to this repository).

.PARAMETER Tei
TEI converted from the DOCX; a relative path is relative to the current directory
(default: local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml next to this repository).

.PARAMETER Output
Report in Markdown; a relative path is relative to the current directory
(default: _/debug/conversion-check.md in the repository).

.PARAMETER Whitespace
Also reports differences in whitespace.

.PARAMETER Help
Shows this help (parameters and examples); -? shows a short overview.

.EXAMPLE
src/scripts/check-conversion.ps1
Compares the default DOCX and TEI of the chapters 00-19.

.EXAMPLE
src/scripts/check-conversion.ps1 -Docx ../local/edition/text/input/docx/MM_II_00-19_po_korr_2026_1106_BL.docx -Whitespace
Compares another DOCX with the default TEI, whitespace included (run from the repository folder).
#>
[CmdletBinding()]
param(
    [string]$Docx = '',
    [string]$Tei = '',
    [string]$Output = '',
    [switch]$Whitespace,
    [switch]$Help
)
if ($Help) { Get-Help $PSCommandPath -Detailed | Out-String; exit 0 }
$ErrorActionPreference = 'Stop'

$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$edition = Join-Path (Split-Path $repo -Parent) 'local/edition'
if (-not $Docx) { $Docx = Join-Path $edition 'text/input/docx/MM_II_00-19_po_korr_2026_1106.docx' }
if (-not $Tei) { $Tei = Join-Path $edition 'text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml' }
if (-not $Output) { $Output = Join-Path $repo '_/debug/conversion-check.md' }

$dir = Split-Path -Parent $Output
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
$arguments = @($Docx, $Tei, '-o', $Output)
if ($Whitespace) { $arguments += '--whitespace' }
& python -I (Join-Path $repo 'src/python/compare_docx_tei.py') @arguments
$code = $LASTEXITCODE
Write-Host "Report: $(Resolve-Path $Output)"
exit $code
