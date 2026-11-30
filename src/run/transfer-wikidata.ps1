# Transfers Wikidata keys from the keyed range files into a newer TEI file (e.g. chapters 00-19)
# via conversion tables of entity IDs (pipeline balbin-transfer-wikidata.xpl,
# configuration ../data/wikidata-insertion.xml, elements bne:transfer).
# Usage: ./transfer-wikidata.ps1 [-Transfers '00-19'] [-Insert]
# -Insert first re-inserts the keys into the range files (insert-wikidata.ps1).
param(
    [string[]]$Transfers = @(),
    [switch]$Insert
)
Push-Location $PSScriptRoot
try {
    if ($Insert) {
        & ./insert-wikidata.ps1
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
    $opts = @('-config=config.xml', 'balbin-transfer-wikidata.xpl')
    if ($Transfers.Count -gt 0) { $opts += "-option:transfers=$($Transfers -join ' ')" }
    & Morgana @opts
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
