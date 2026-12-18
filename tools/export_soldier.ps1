# Re-export edits only. Creation and gameplay integration are intentionally separate.
[CmdletBinding()]
param(
    [string]$Aseprite = 'C:\Program Files\Aseprite\Aseprite.exe',
    [string]$Godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe",
    [switch]$VialOnly,
    [switch]$FormsOnly,
    [switch]$MotionOnly,
    [switch]$Trial,
    [switch]$Intake,
    [switch]$Count,
    [switch]$ExportOnly
)
$ErrorActionPreference = 'Stop'
if (([int]$Trial.IsPresent + [int]$Intake.IsPresent + [int]$Count.IsPresent) -gt 1) { throw 'Choose a single edition.' }
if ($Count) { $Intake = $true }
$root = Split-Path -Parent $PSScriptRoot
$parts = Join-Path $PSScriptRoot 'aseprite\hero\pack_soldier.lua'
$stage = Join-Path $root ('.godot\hero-export-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null
$names = if ($FormsOnly) { 'blade_forms' } elseif ($VialOnly) { 'amber_vial' } elseif ($MotionOnly) { 'motion_56' } else { 'wanderer_48','wanderer_56','wanderer_64','motion_56','amber_vial','blade_forms' }
foreach ($name in $names) {
    if (($Trial -or $Intake) -and $name -like 'wanderer_*') { continue }
    $arts = [int]($name -eq 'blade_forms')
    $vial = [int]($name -eq 'amber_vial')
    $size = if ($vial -or $arts) { 56 } else { [int]$name.Split('_')[1] }
    $motion = [int]($name -eq 'motion_56' -or $vial -or $arts)
    $columns = if ($motion) { 16 } else { 6 }
    $asset = if ($Count) { "characters/soldier/count/$name" } elseif ($Intake) { "characters/soldier/intake/$name" } elseif ($Trial) { "characters/soldier/trial/$name" } else { "characters/soldier/$name" }
    $source = Join-Path $root "art_source/$asset.aseprite"
    $hash = (Get-FileHash -LiteralPath $source).Hash
    & $Aseprite -b --script-param "source=$source" --script-param "root=$root" --script-param "size=$size" --script-param "dest=$stage" --script-param "motion=$motion" --script-param "vial=$vial" --script-param "arts=$arts" --script-param "trial=$([int]($Trial -or $Intake))" --script-param "intake=$([int]$Intake.IsPresent)" --script $parts | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "Layer export failed for $source" }
    $rig = Get-Content -LiteralPath "$stage\${name}_rig.json" -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($rig.size -ne $size -or $rig.frames.Count -lt 1 -or $rig.version -ne 1) { throw "Invalid rig for $size" }
    & "$PSScriptRoot\export_art.ps1" -Aseprite $Aseprite -Asset $asset -Columns $columns -ExportOnly
    $sheet = Get-Content -LiteralPath "$root\assets\$asset.json" -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($sheet.frames.Count -ne $rig.frames.Count) { throw "Frame mismatch for $size" }
    if ($motion) {
        if ($sheet.meta.frameTags.Count -ne $rig.tags.Count) { throw 'Motion tag mismatch' }
        for ($i = 0; $i -lt $rig.frames.Count; ++$i) {
            if ($sheet.frames[$i].duration -ne $rig.frames[$i].ms) { throw "Timing mismatch at $i" }
        }
    }
    foreach ($suffix in '_rig.json','_parts.png','_vigil.png','_warden.png') {
        $path = Join-Path $stage "$name$suffix"
        $out = Join-Path $root "assets/$asset$suffix"
        if (!(Test-Path -LiteralPath $out) -or (Get-FileHash -LiteralPath $out).Hash -ne (Get-FileHash -LiteralPath $path).Hash) {
            Copy-Item -LiteralPath $path -Destination $out -Force
        }
        Remove-Item -LiteralPath $path
    }
    if ((Get-FileHash -LiteralPath $source).Hash -ne $hash) { throw 'Master changed during export' }
}
[System.IO.Directory]::Delete($stage)
if (!$ExportOnly) {
    $log = Join-Path $root '.godot\hero-import.log'
    & $Godot --headless --path $root --log-file $log --import | Out-Host
    if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath $log -Pattern 'ERROR:' -Quiet)) { throw "Godot import failed. Check $log" }
}
