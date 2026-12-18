# Read the saved drawings back to staging and compare both published files.
[CmdletBinding()]
param([string]$Aseprite='C:\Program Files\Aseprite\Aseprite.exe')
$ErrorActionPreference='Stop'
$base='characters/enemies/veyr_cast'
$root=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\..'))
$stage=Join-Path $root 'reviews/held_sea/4d4/cast/readback'
[IO.Directory]::CreateDirectory($stage)|Out-Null
$rows=Get-Content -LiteralPath "$root/scripts/veyr_cast/roster.json" -Raw -Encoding UTF8 | ConvertFrom-Json
$items=@('courts','mender')+@($rows.stem)
foreach ($name in $items) {
    $source="$root/art_source/$base/$name.aseprite"
    $target="$root/assets/$base/$name"
    $cols=if ($name -eq 'courts') {4} else {8}
    $count=if ($name -in @('courts','mender')) {8} else {32}
    & $Aseprite --batch --list-layers --list-tags $source --format json-array --sheet-type rows --sheet-columns $cols --sheet "$stage/$name.png" --data "$stage/$name.json" | Out-Host
    if ($LASTEXITCODE) {throw "Readback failed for $name"}
    foreach ($ext in 'png','json') {
        if ((Get-FileHash -LiteralPath "$stage/$name.$ext").Hash -ne (Get-FileHash -LiteralPath "$target.$ext").Hash) {throw "$name.$ext differs"}
    }
    $info=Get-Content -LiteralPath "$target.json" -Raw -Encoding UTF8|ConvertFrom-Json
    if (!$info.meta.frameTags -or $info.frames.Count -ne $count) {throw "Timing metadata missing for $name"}
    if ($count -eq 32 -and ($info.frames|Measure-Object -Property duration -Sum).Sum -ne 4000) {throw "Timing drift at $name"}
    $import=Get-Content -LiteralPath "$target.png.import" -Raw
    if ($import -notmatch 'compress/mode=0' -or $import -notmatch 'mipmaps/generate=false') {throw "Texture import $name"}
    Write-Output "PASS $name ($count frames)"
}
Write-Output "$($items.Count) masters and $($items.Count*2) identical exports."
