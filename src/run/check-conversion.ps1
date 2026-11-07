# Compares the text of a translation DOCX with the TEI converted from it
# (regression test of the DOCX -> TEI conversion). See docs/conversion-check.md.
# Exit code: 0 = no text differences, 1 = differences found.
param(
    [string]$Docx = '../../../local/edition/text/input/docx/MM_II_00-19_po_korr_2026_1106.docx',
    [string]$Tei = '../../../local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-19.xml',
    [string]$Output = '../../_/debug/conversion-check.md',
    [switch]$Whitespace
)
Push-Location $PSScriptRoot
try {
    $dir = Split-Path -Parent $Output
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
    $opts = @($Docx, $Tei, '-o', $Output)
    if ($Whitespace) { $opts += '--whitespace' }
    & python -I ../python/compare_docx_tei.py @opts
    $code = $LASTEXITCODE
    Write-Host "Report: $(Resolve-Path $Output)"
    exit $code
}
finally {
    Pop-Location
}
