# Defaults to a read-only plan. Network use always requires -Execute.
[CmdletBinding()]
param(
    [string]$Id,
    [switch]$DryRun,
    [switch]$Execute,
    [switch]$RestoreOnly,
    [switch]$NoImport,
    [switch]$Initialize,
    [ValidateRange(1,10000)][int]$MaxRequests=4,
    [ValidateRange(0,100000)][double]$MaxSeconds=10,
    [ValidateRange(0,10000000)][int]$MaxCredits=400,
    [ValidatePattern('^[0-9a-fA-F]{64}$')][string]$ReplaceSha256,
    [string]$Godot="$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe"
)
$ErrorActionPreference = 'Stop'
$python=Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'Programs\Python\Python314\python.exe'
if (!(Test-Path -LiteralPath $python -PathType Leaf)) { $python=(Get-Command 'python.exe' -CommandType Application -ErrorAction Stop).Source }
if (([int]$DryRun.IsPresent + [int]$Execute.IsPresent + [int]$RestoreOnly.IsPresent + [int]$Initialize.IsPresent) -gt 1) { throw 'Choose only one mode.' }
$options = @('--limit',"$MaxRequests",'--seconds',$MaxSeconds.ToString([Globalization.CultureInfo]::InvariantCulture),'--budget',"$MaxCredits")
if ($Id) { $options += @('--id',$Id) }
if ($ReplaceSha256) { $options += @('--replace-sha256',$ReplaceSha256) }
if ($Initialize) { $options += '--init' }
elseif ($Execute) { $options += '--execute' }
elseif ($RestoreOnly) { $options += '--restore' }
else { $options += '--dry-run' }
& $python -I -B "$PSScriptRoot\audio.py" @options
if ($LASTEXITCODE -ne 0) { exit 1 }
if (($Execute -or $RestoreOnly) -and !$NoImport) {
    $root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
    $log = Join-Path $root '.godot\audio-import.log'
    & $Godot --headless --path $root --log-file $log --import -- --trial | Out-Null
    if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath $log -Pattern 'ERROR:' -Quiet)) { throw 'Godot import failed. Review .godot/audio-import.log.' }
    Write-Output 'Godot import complete.'
}
