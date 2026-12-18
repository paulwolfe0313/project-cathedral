[CmdletBinding()]
param(
    [string]$Aseprite = 'C:\Program Files\Aseprite\Aseprite.exe',
    [string]$Godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe",
    [switch]$ExportOnly
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$assets = 'masonry/abutments architecture/scaffold props/reliquary vegetation/herbarium foregrounds/thorns lighting/halo water/crowns animated/mill weather/mist architecture/market_row'.Split(' ')
foreach ($id in 'market nave loft cell sump court kiln weir'.Split(' ')) {
    $assets += "architecture/$id"
    $assets += "backgrounds/$($id)_horizon"
}
foreach ($asset in $assets) {
    & "$PSScriptRoot/export_art.ps1" -Asset "environment/$asset" -Columns 1 -Aseprite $Aseprite -ExportOnly
}
if (!$ExportOnly) {
    & $Godot --headless --path $root --log-file "$root\.godot\world-import.log" --import -- --trial | Out-Null
    if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath "$root\.godot\world-import.log" -Pattern "ERROR:" -Quiet)) { throw 'World import failed.' }
}
