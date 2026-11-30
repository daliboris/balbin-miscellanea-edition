# Processes the OpenRefine exports: downloads the Wikidata records, builds the TEI registers (incl. entities
# without a Wikidata record, configuration ../data/wikidata-insertion.xml), embeds them into the keyed
# texts of the transfers (*.full.xml) and merges the exports
# (pipeline balbin-openrefine-to-tei.xpl).
# Usage: ./openrefine-to-tei.ps1 [-Stages 'download','convert','embed','merge'] [-Cached] [-DebugOutput]
# Without -Stages all stages run (always in the order download, convert, embed, merge).
# -Cached reuses the TEI entities converted earlier (force-conversion=false).
param(
    [ValidateSet('download', 'convert', 'embed', 'merge')]
    [string[]]$Stages = @(),
    [switch]$Cached,
    [switch]$DebugOutput
)
Push-Location $PSScriptRoot
try {
    $opts = @('-config=config.xml', 'balbin-openrefine-to-tei.xpl')
    if ($Stages.Count -gt 0) { $opts += "-option:stages=$($Stages -join ' ')" }
    if ($Cached) { $opts += '-option:force-conversion=false' }
    if ($DebugOutput) { $opts += '-option:debug-path=../../_/debug/openrefine-to-tei' }
    & Morgana @opts
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
