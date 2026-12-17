# From the project root:
# powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\export_art.ps1
# Asset is relative to art_source, without its extension. No source files are saved.
[CmdletBinding()]
param(
    [ValidatePattern('^[a-zA-Z0-9_-]+(/[a-zA-Z0-9_-]+)*$')]
    [string]$Asset = 'environment/props/gothic_torch',
    [ValidateRange(1, 1024)]
    [int]$Columns = 8,
    [string]$Aseprite = 'C:\Program Files\Aseprite\Aseprite.exe',
    [string]$Godot = "$env:USERPROFILE\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe",
    [switch]$ExportOnly
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root "art_source/$Asset.aseprite"
$target = Join-Path $root "assets/$Asset"
$name = Split-Path -Leaf $target
$required = @($source, $Aseprite)
if (!$ExportOnly) { $required += $Godot }
foreach ($path in $required) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing file: $path" }
}

# Export under the final basename so meta.image stays portable. Don't publish
# either output until Aseprite has returned a complete pair.
$stage = Join-Path $root ('.godot/art-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null
$png = Join-Path $stage "$name.png"
$json = Join-Path $stage "$name.json"
try {
    & $Aseprite --batch --list-layers --list-tags $source --format json-array --sheet-type rows --sheet-columns $Columns --sheet $png --data $json | Out-Host
    if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $png) -or !(Test-Path -LiteralPath $json)) {
        throw "Aseprite export failed for $source"
    }
    $data = Get-Content -LiteralPath $json -Raw -Encoding UTF8 | ConvertFrom-Json
    if (!$data.frames.Count -or !$data.meta.frameTags -or $data.meta.image -ne "$name.png") {
        throw "Expected a tagged animation and a matching texture in $json"
    }
    $outDir = Split-Path -Parent $target
    if (!(Test-Path -LiteralPath $outDir)) { New-Item -ItemType Directory -Path $outDir | Out-Null }
    foreach ($file in @($png, $json)) {
        $dest = Join-Path $outDir (Split-Path -Leaf $file)
        if (!(Test-Path -LiteralPath $dest) -or (Get-FileHash -LiteralPath $file).Hash -ne (Get-FileHash -LiteralPath $dest).Hash) {
            Copy-Item -LiteralPath $file -Destination $dest -Force
        }
    }
    Write-Host "Exported $($data.frames.Count) frames, $($data.meta.size.w) x $($data.meta.size.h) px to assets/$Asset"
} finally {
    foreach ($file in @($png, $json)) {
        if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file }
    }
    [System.IO.Directory]::Delete($stage)
}

if ($ExportOnly) { return }

# Import before loading the texture through ResourceLoader.
function Invoke-ArtGodot {
    param([string]$Step, [string[]]$Options)
    $log = Join-Path $root ".godot/art-$Step.log"
    & $Godot --headless --path $root --log-file $log @Options | Out-Host
    if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath $log -Pattern '^(SCRIPT )?ERROR:' -Quiet)) {
        throw "Godot $Step failed. Check $log"
    }
}
Invoke-ArtGodot -Step 'import' -Options @('--import')
Invoke-ArtGodot -Step 'frames' -Options @('--script', 'res://tools/godot/build_sprite_frames.gd', '--', "res://assets/$Asset.json")
