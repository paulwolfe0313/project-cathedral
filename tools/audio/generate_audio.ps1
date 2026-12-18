[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][ValidatePattern('^[a-z][a-z0-9_]+$')][string]$Id,
    [switch]$Execute, [switch]$RestoreOnly, [switch]$NoImport, [switch]$DryRun,
    [int]$MaxCredits=400, [string]$ReplaceSha256
)
& "$PSScriptRoot\generate_batch.ps1" @PSBoundParameters -MaxRequests 1
if ($LASTEXITCODE -ne 0) { exit 1 }
