# Export the two saved masters, including untrimmed transparency and anchored
# per-layer regions. Build thumbnails and mutable work in a disposable folder.
[CmdletBinding()]
param(
	[string] $Aseprite='C:\Program Files\Aseprite\Aseprite.exe',
	[string] $Stage,
	[switch] $Publish
)
$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path (Split-Path $PSScriptRoot))
$master = Join-Path $root 'art_source\characters\last_hero'
$target = Join-Path $root 'assets\characters\last_hero'
if (!$Stage) { $Stage = Join-Path $root ('.godot\last_hero_' + [guid]::NewGuid().ToString('N')) }
if (Test-Path -LiteralPath $Stage) { throw 'Use a fresh stage.' }
New-Item -Path $Stage -ItemType Directory -Force | Out-Null
foreach ($item in 'linen','baton') {
	$source = Join-Path $master "$item.aseprite"
	$hash = (Get-FileHash -LiteralPath $source).Hash
	$columns = if ($item -eq 'linen') { 22 } else { 1 }
	& $Aseprite -b --list-tags --list-layers $source --format json-array --sheet-type rows --sheet-columns $columns --sheet "$Stage\$item.png" --data "$Stage\$item.json" | Out-Host
	if ($LASTEXITCODE) { throw 'Could not export sheet' }
	if ($item -eq 'linen') {
		& $Aseprite -b --script-param "root=$root" --script-param "dest=$Stage" --script-param "source=$source" --script-param 'motion=1' --script-param 'size=56' --script-param 'intake=1' --script-param 'trial=1' --script "$root\tools\aseprite\hero\pack_soldier.lua" | Out-Host
		if ($LASTEXITCODE) { throw 'Failed to pack hero' }
		foreach ($suffix in '_parts.png','_rig.json') { Copy-Item -LiteralPath "$Stage\motion_56$suffix" -Destination "$Stage\linen$suffix" }
		$rig=Get-Content -Raw -LiteralPath "$Stage\linen_rig.json" | ConvertFrom-Json
		$sheet=Get-Content -Raw -LiteralPath "$Stage\linen.json" | ConvertFrom-Json
		if ($sheet.frames.Count -ne $rig.frames.Count -or $sheet.meta.frameTags.Count -ne $rig.tags.Count) { throw 'Timeline mismatch' }
		$next=0
		foreach($tag in $rig.tags){
			if ($tag[1] -ne $next) { throw 'Tag overlap or gap' }
			$next = $tag[2]+1
		}
		if ($next -ne $rig.frames.Count) { throw 'Unlabelled tail' }
		for($i=0;$i -lt $rig.frames.Count;$i++) {
			if ($sheet.frames[$i].duration -ne $rig.frames[$i].ms -or $sheet.frames[$i].trimmed -or $sheet.frames[$i].rotated) { throw "Bad cel $i" }
		}
	}
	if ($hash -ne (Get-FileHash -LiteralPath $source).Hash) { throw 'Master changed during export' }
}
foreach ($asset in 'linen.png','linen.json','linen_parts.png','linen_rig.json','baton.png','baton.json') {
	$path=Join-Path $target $asset
	$new=Join-Path $Stage $asset
	if ((Test-Path -LiteralPath $path) -and (Get-FileHash -LiteralPath $new).Hash -eq (Get-FileHash -LiteralPath $path).Hash) {
		Write-Output "Verified $asset"
	} elseif ($Publish) {
		[IO.Directory]::CreateDirectory($target) | Out-Null
		Copy-Item -LiteralPath $new -Destination $path -Force
		Write-Output "Published $asset"
	} else {
		throw "Different $asset. Inspect the stage before publishing."
	}
}
