# Inserts Wikidata identifiers from the OpenRefine exports into the TEI edition, range by range
# (pipeline balbin-insert-wikidata.xpl, configuration ../data/wikidata-insertion.xml).
# Usage: ./insert-wikidata.ps1 [-Ranges '16-19','17-19'] [-DebugOutput]
# Without -Ranges all ranges of the configuration are processed.
param(
    [string[]]$Ranges = @(),
    [switch]$DebugOutput
)
Push-Location $PSScriptRoot
try {
    $opts = @('-config=config.xml', 'balbin-insert-wikidata.xpl')
    if ($Ranges.Count -gt 0) { $opts += "-option:ranges=$($Ranges -join ' ')" }
    if ($DebugOutput) { $opts += '-option:debug-path=../../_/debug/insert-wikidata' }
    & Morgana @opts
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
