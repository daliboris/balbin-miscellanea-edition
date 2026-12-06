<#
.SYNOPSIS
Transfers Wikidata keys from the keyed range files into a newer TEI file (e.g. chapters 00-19).

.DESCRIPTION
Runs src/run/balbin-transfer-wikidata.xpl in MorganaXProc-IIIse with the project configuration
src/run/config.xml (Saxon 13). The keys are carried over via conversion tables of entity IDs; the transfers
are configured in src/data/wikidata-insertion.xml (elements bne:transfer). Same behaviour as
transfer-wikidata.sh.

.PARAMETER Transfers
Ids of the transfers to process, e.g. '00-19' (default: all transfers of the configuration).

.PARAMETER Insert
First re-inserts the keys into the range files (insert-wikidata.ps1).

.PARAMETER Help
Shows this help (parameters and examples); -? shows a short overview.

.EXAMPLE
src/scripts/transfer-wikidata.ps1
Processes all transfers of the configuration.

.EXAMPLE
src/scripts/transfer-wikidata.ps1 -Transfers '00-19' -Insert
Re-inserts the keys into the range files, then transfers them into 00-19.
#>
[CmdletBinding()]
param(
    [string[]]$Transfers = @(),
    [switch]$Insert,
    [switch]$Help
)
if ($Help) { Get-Help $PSCommandPath -Detailed | Out-String; exit 0 }
$ErrorActionPreference = 'Stop'

if ($Insert) {
    & (Join-Path $PSScriptRoot 'insert-wikidata.ps1')
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
$run = Join-Path (Split-Path $PSScriptRoot -Parent) 'run'
$options = @("-config=$(Join-Path $run 'config.xml')", (Join-Path $run 'balbin-transfer-wikidata.xpl'))
if ($Transfers.Count -gt 0) { $options += "-option:transfers=$($Transfers -join ' ')" }
Morgana @options
exit $LASTEXITCODE
