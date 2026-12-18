# Windows' built-in Media Foundation. Source is a Godot Movie Maker AVI with PCM sound.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][ValidatePattern('^[a-z0-9_]+$')][string]$Name)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$source=Join-Path $root ".godot\audio-review\$Name.avi"
$out=Join-Path $root "reviews\held_sea\$Name.mp4"
if (!(Test-Path -LiteralPath $source)) { throw 'Missing AVI recording.' }
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null=[Windows.Storage.StorageFile,Windows.Storage,ContentType=WindowsRuntime]
$null=[Windows.Media.Transcoding.MediaTranscoder,Windows.Media.Transcoding,ContentType=WindowsRuntime]
$null=[Windows.Media.Transcoding.PrepareTranscodeResult,Windows.Media.Transcoding,ContentType=WindowsRuntime]
$null=[Windows.Media.MediaProperties.MediaEncodingProfile,Windows.Media,ContentType=WindowsRuntime]
$null=[Windows.Media.MediaProperties.VideoEncodingQuality,Windows.Media,ContentType=WindowsRuntime]
function Wait-CathedralOperation($operation,[type]$resultType) {
    $method=[System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' } | Select-Object -First 1
    $task=$method.MakeGenericMethod($resultType).Invoke($null,@($operation))
    return $task.GetAwaiter().GetResult()
}
$src=Wait-CathedralOperation ([Windows.Storage.StorageFile]::GetFileFromPathAsync($source)) ([Windows.Storage.StorageFile])
$tmp=Join-Path $root ('.godot\audio-review\'+[guid]::NewGuid().ToString('N')+'.mp4')
[IO.File]::WriteAllBytes($tmp,[byte[]]@())
$dest=Wait-CathedralOperation ([Windows.Storage.StorageFile]::GetFileFromPathAsync($tmp)) ([Windows.Storage.StorageFile])
$profile=[Windows.Media.MediaProperties.MediaEncodingProfile]::CreateMp4([Windows.Media.MediaProperties.VideoEncodingQuality]::HD720p)
$profile.Video.Width=640
$profile.Video.Height=360
$profile.Video.Bitrate=4600000
$profile.Audio.Bitrate=192000
$profile.Audio.SampleRate=48000
$transcoder=[Windows.Media.Transcoding.MediaTranscoder]::new()
$result=Wait-CathedralOperation ($transcoder.PrepareFileTranscodeAsync($src,$dest,$profile)) ([Windows.Media.Transcoding.PrepareTranscodeResult])
if (!$result.CanTranscode) { throw ("Transcoder status "+$result.FailureReason) }
$action=$result.TranscodeAsync()
$method=[System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncActionWithProgress`1' } | Select-Object -First 1
$task=$method.MakeGenericMethod([double]).Invoke($null,@($action))
$null=$task.GetAwaiter().GetResult()
if ((Get-Item -LiteralPath $tmp).Length -lt 5000) {throw "Empty transcode"}
Copy-Item -LiteralPath $tmp -Destination $out -Force
[IO.File]::Delete($tmp)
Get-Item -LiteralPath $out | Select-Object Name,Length
