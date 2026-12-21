[CmdletBinding()]
param(
    [string]$Aseprite = 'C:\Program Files\Aseprite\Aseprite.exe',
    [switch]$CheckOnly
)
# Reopen the saved, edited actors. Generate staged and production sheets
# separately to detect source drift or accidentally exposed marker layers.
$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\..'))
$src = Join-Path $root 'art_source\characters\last_cast'
$art = Join-Path $root 'assets\characters\last_cast'
$stage = Join-Path $root 'reviews\held_sea\4d5\cast\readback'
[IO.Directory]::CreateDirectory($stage) | Out-Null
& $Aseprite --batch --script-param "root=$root" --script-param "source=$src" --script-param "dest=$stage" --script "$PSScriptRoot\review.lua" | Out-Host
if ($LASTEXITCODE) {throw 'Aseprite pose readback failed.'}
foreach ($stem in 'mask','guard') {
    $master = Join-Path $src "$stem.aseprite"
    $initial = (Get-FileHash -LiteralPath $master).Hash
    & $Aseprite --batch --list-layers --list-tags $master --format json-array --sheet-type rows --sheet-columns 12 --sheet "$stage\$stem.png" --data "$stage\$stem.json" | Out-Host
    if ($LASTEXITCODE) {throw "Aseprite export failed for $stem"}
    $meta = Get-Content -Raw -LiteralPath "$stage\$stem.json" | ConvertFrom-Json
    $pins = Get-Content -Raw -LiteralPath "$stage\${stem}_marks.json" | ConvertFrom-Json
    if ($pins.marks.Count -ne $meta.frames.Count -or $meta.meta.size.w -ne 2304) {throw "$stem sheet mismatch"}
    foreach ($tag in $meta.meta.frameTags) {
        $score = $pins.tags.($tag.name)
        if ($tag.from -ne $score[0] -or $tag.to -ne $score[0]+$score.Count-3) {throw "$stem tag $($tag.name)"}
    }
    if (!$CheckOnly) {
        & "$root\tools\export_art.ps1" -Asset "characters/last_cast/$stem" -Aseprite $Aseprite -Columns 12 -ExportOnly
        Copy-Item -LiteralPath "$stage\${stem}_marks.json" -Destination $art -Force
    }
    foreach ($file in "$stem.png","$stem.json","${stem}_marks.json") {
        if ((Get-FileHash -LiteralPath "$stage\$file").Hash -ne (Get-FileHash -LiteralPath "$art\$file").Hash) {
            throw "Production copy does not match staged $file"
        }
    }
    if ($CheckOnly) {
        $data=Get-Content -LiteralPath "$art\$stem.png.import" -Raw
        if ($data -notmatch 'mipmaps/generate=false' -or $data -notmatch 'compress/mode=0') {throw "$stem import"}
    }
    if ((Get-FileHash -LiteralPath $master).Hash -ne $initial) {throw "$stem edited during export"}
    Write-Output "PASS $stem source $initial | $($meta.frames.Count) frames"
}
