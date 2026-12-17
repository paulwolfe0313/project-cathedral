[CmdletBinding()]
param(
    [string]$Aseprite = 'C:\Program Files\Aseprite\Aseprite.exe',
    [string]$Godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe",
    [switch]$ExportOnly
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$names = 'main_menu rose_window panels equipment_slots skill_nodes selection inventory_icons illuminations hud controller_prompts cartography map_vignettes'.Split(" ")
foreach ($name in $names) {
    & "$PSScriptRoot/export_art.ps1" -Asset "ui/$name" -Columns 1 -Aseprite $Aseprite -ExportOnly
}
if (!$ExportOnly) {
    & $Godot --headless --path $root --import -- --trial
    if ($LASTEXITCODE -ne 0) { throw 'UI texture import failed' }
}
