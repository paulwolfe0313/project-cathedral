# Reopen saved layers and publish each actor. No generation during export.
[CmdletBinding()]
param(
    [string]$Actors = 'sentinel archer guardian penitent halberdier sister hound wraith pell antler',
    [string]$Aseprite = 'C:\Program Files\Aseprite\Aseprite.exe',
    [string]$Godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe",
    [switch]$ExportOnly,
    [switch]$Trial
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$folder = if ($Trial) { 'watch_trial' } else { 'watch' }
$stage = Join-Path $root ".godot/$folder-export"
New-Item -ItemType Directory -Path $stage -Force | Out-Null
foreach ($id in $Actors.Split(' ')) {
    if ($id -notmatch '^[a-z]+$') { throw 'Invalid id' }
    $asset = "characters/enemies/$folder/$id"
    $src = Join-Path $root "art_source/$asset.aseprite"
    $before = (Get-FileHash -LiteralPath $src).Hash
    $meta = Join-Path $stage "$id.json"
    & $Aseprite -b --script-param "root=$root" --script-param "kind=$id" --script-param "source=$src" --script-param "dest=$meta" --script "$PSScriptRoot/aseprite/watch/survey.lua" | Out-Host
    if ($LASTEXITCODE) { throw "Invalid markers in $id" }
    $columns = if ($id -in 'antler','pell') { 12 } else { 14 }
    & "$PSScriptRoot/export_art.ps1" -Aseprite $Aseprite -Asset $asset -Columns $columns -ExportOnly
    $target = Join-Path $root "assets/$asset"
    $sheet = Get-Content -Raw -LiteralPath "$target.json" | ConvertFrom-Json
    $data = Get-Content -Raw -LiteralPath $meta | ConvertFrom-Json
    if ($sheet.frames.Count -ne $data.frames.Count -or (Get-FileHash -LiteralPath $src).Hash -ne $before) { throw "Mismatch on $id" }
    $atlas = "$target.page.png"
    if (!(Test-Path -LiteralPath $atlas) -or (Get-FileHash -LiteralPath $atlas).Hash -ne (Get-FileHash -LiteralPath "$meta.png").Hash) {
        Copy-Item -LiteralPath "$meta.png" -Destination $atlas -Force
    }
    $output = "$target.points.json"
    if (!(Test-Path -LiteralPath $output) -or (Get-FileHash -LiteralPath $output).Hash -ne (Get-FileHash -LiteralPath $meta).Hash) {
        Copy-Item -LiteralPath $meta -Destination $output -Force
    }
}
if (!$ExportOnly) {
    $log = Join-Path $stage 'import.log'
    & $Godot --headless --path $root --import --log-file $log | Out-Null
    if ($LASTEXITCODE -or (Select-String -LiteralPath $log -Pattern 'ERROR:' -Quiet)) { throw "Check $log" }
}
