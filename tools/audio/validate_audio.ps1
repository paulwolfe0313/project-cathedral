[CmdletBinding()]
param([string]$Id)
$ErrorActionPreference='Stop'
$python=Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'Programs\Python\Python314\python.exe'
if (!(Test-Path -LiteralPath $python -PathType Leaf)) { $python=(Get-Command 'python.exe' -CommandType Application -ErrorAction Stop).Source }
$options = @('--validate')
if ($Id) { $options += @('--id',$Id) }
& $python -I -B "$PSScriptRoot\audio.py" @options
if ($LASTEXITCODE -ne 0) { exit 1 }
