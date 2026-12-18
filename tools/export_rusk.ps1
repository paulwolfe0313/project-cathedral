# Publish only the two saved layered masters. Neither generator is run here.
[CmdletBinding()]
param([switch]$Verify, [string]$Aseprite = 'C:\Program Files\Aseprite\Aseprite.exe')
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
function Test-IdenticalArt([string]$Published, [string]$Staged) {
    if ((Get-FileHash -LiteralPath $Published).Hash -ne (Get-FileHash -LiteralPath $Staged).Hash) {
        throw "Re-export mismatch $Published"
    }
    Write-Output "MATCH $Published"
}
if ($Verify) {
    $stage = Join-Path $root ('reviews/held_sea/4d3/rusk/check-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $stage | Out-Null
    foreach ($pair in @(@('characters/enemies/count/rusk',14,265,22),@('environment/count/scales',8,32,11))) {
        $key = $pair[0]
        $src = Join-Path $root "art_source/$key.aseprite"
        $published = Join-Path $root "assets/$key"
        $dest = Join-Path $stage (Split-Path -Leaf $published)
        $before = (Get-FileHash -LiteralPath $src).Hash
        & $Aseprite --batch --list-layers --list-tags $src --format json-array --sheet-type rows --sheet-columns $pair[1] --sheet "$dest.png" --data "$dest.json" | Out-Host
        if ($LASTEXITCODE) { throw "Could not reopen $src" }
        $info = Get-Content -Raw -LiteralPath "$dest.json" | ConvertFrom-Json
        if ($info.frames.Count -ne $pair[2] -or $info.meta.frameTags.Count -ne $pair[3]) { throw "Metadata mismatch $key" }
        Test-IdenticalArt "$published.png" "$dest.png"
        Test-IdenticalArt "$published.json" "$dest.json"
        if ($key -like '*/rusk') {
            & $Aseprite -b --script-param "root=$root" --script-param "source=$src" --script-param "dest=$dest.points.json" --script "$PSScriptRoot/aseprite/count/survey_rusk.lua" | Out-Host
            if ($LASTEXITCODE) { throw 'Unable to read guide layers' }
            Test-IdenticalArt "$published.points.json" "$dest.points.json"
            Test-IdenticalArt "$published.page.png" "$dest.points.json.png"
        }
        if ($before -ne (Get-FileHash -LiteralPath $src).Hash) { throw "Source hash changed $src" }
        Write-Output "Preserved $before  $src"
    }
    return
}
$stage = Join-Path $root '.godot/rusk-export'
New-Item -ItemType Directory -Path $stage -Force | Out-Null
function Copy-UpdatedArt([string]$Source, [string]$Target) {
    if (!(Test-Path -LiteralPath $Target) -or (Get-FileHash -LiteralPath $Target).Hash -ne (Get-FileHash -LiteralPath $Source).Hash) {
        Copy-Item -LiteralPath $Source -Destination $Target -Force
    }
}
$asset = 'characters/enemies/count/rusk'
$src = Join-Path $root "art_source/$asset.aseprite"
$before = (Get-FileHash -LiteralPath $src).Hash
$meta = Join-Path $stage 'rusk.json'
& $Aseprite -b --script-param "root=$root" --script-param "source=$src" --script-param "dest=$meta" --script "$PSScriptRoot/aseprite/count/survey_rusk.lua" | Out-Host
if ($LASTEXITCODE) { throw 'Invalid markers in Rusk' }
& "$PSScriptRoot/export_art.ps1" -Aseprite $Aseprite -Asset $asset -Columns 14 -ExportOnly
$target = Join-Path $root "assets/$asset"
$sheet = Get-Content -Raw -LiteralPath "$target.json" | ConvertFrom-Json
$data = Get-Content -Raw -LiteralPath $meta | ConvertFrom-Json
if ($sheet.frames.Count -ne $data.frames.Count -or (Get-FileHash -LiteralPath $src).Hash -ne $before) { throw 'Mismatch on Rusk' }
Copy-UpdatedArt "$meta.png" "$target.page.png"
Copy-UpdatedArt $meta "$target.points.json"
& "$PSScriptRoot/export_art.ps1" -Aseprite $Aseprite -Asset 'environment/count/scales' -Columns 8 -ExportOnly
Write-Output 'Saved Rusk and weighing beds exported. Reimport PNGs before testing.'