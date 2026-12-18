# Only saved .aseprite sources are read here. Drawing recipes are never invoked.
# -Verify also reopens the earlier sources reused by this wing and leaves proof under reviews/.
[CmdletBinding()]
param(
    [switch]$Verify,
    [string]$Aseprite = 'C:\Program Files\Aseprite\Aseprite.exe'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if ($Verify) {
    $stage = Join-Path $root ('reviews/held_sea/4d3/places/recheck-' + [guid]::NewGuid().ToString('N'))
} else {
    $stage = Join-Path $root ('.godot/count-plates-' + [guid]::NewGuid().ToString('N'))
}
New-Item -ItemType Directory -Path $stage | Out-Null
Write-Output "Staging $stage"
$plan = @('office','archive','ropewalk','cistern','yard','lift','rig','crew','signatures') |
    ForEach-Object { "environment/count/$_" }
$plan += 'characters/enemies/count/raker'
if ($Verify) {
    $plan += @('environment/intake/ninth','environment/intake/rigging','environment/intake/beyond')
}
foreach ($asset in $plan) {
    $id = Split-Path -Leaf $asset
    $src = Join-Path $root "art_source/$asset.aseprite"
    $dest = Join-Path $stage $id
    $runtime = Join-Path $root "assets/$asset"
    $before = (Get-FileHash -LiteralPath $src).Hash
    & $Aseprite --batch --script-param "source=$src" --script-param "id=$id" --script-param "report=$dest.txt" --script "$PSScriptRoot/aseprite/count/check_places.lua" | Out-Host
    if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath "$dest.txt")) { throw "Plate verification failed $id" }
    Get-Content -LiteralPath "$dest.txt"
    $formats = @('png','json')
    if ($id -eq 'raker') {
        & $Aseprite --batch --script-param "source=$src" --script-param "dest=$dest.points.json" --script "$PSScriptRoot/aseprite/count/read_rake.lua" | Out-Host
        if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath "$dest.points.json")) { throw 'Worker guides invalid' }
        $formats += 'points.json'
    }
    if ($Verify) {
        & $Aseprite --batch --list-layers --list-tags $src --format json-array --sheet-type rows --sheet-columns 8 --sheet "$dest.png" --data "$dest.json" | Out-Host
        if ($LASTEXITCODE -ne 0) { throw "Re-export failed $id" }
        foreach ($format in $formats) {
            $sha = (Get-FileHash -LiteralPath "$dest.$format").Hash
            if ($sha -ne (Get-FileHash -LiteralPath "$runtime.$format").Hash) { throw "Re-export mismatch $id.$format" }
            Write-Output "MATCH $sha  $id.$format"
        }
    } else {
        & "$PSScriptRoot/export_art.ps1" -Asset $asset -Columns 8 -Aseprite $Aseprite -ExportOnly
        if ($id -eq 'raker') {
            Copy-Item -LiteralPath "$dest.points.json" -Destination "$runtime.points.json" -Force
        }
    }
    if ($before -ne (Get-FileHash -LiteralPath $src).Hash) { throw "Master hash changed $id" }
    Write-Output "PRESERVED $before  $id.aseprite"
}
