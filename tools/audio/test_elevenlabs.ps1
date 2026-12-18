#requires -Version 5.1
# No calls to /user, subscription, models, voices or sound-generation.
[CmdletBinding()]
param([switch]$CheckTLS)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\credential_format.ps1"
try {
    $path = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'ProjectCathedral\Credentials\elevenlabs.dpapi'
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw 'Missing' }
    $acl = Get-Acl -LiteralPath (Split-Path -Parent $path)
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    if (!$acl.AreAccessRulesProtected) { throw 'Permissions' }
    foreach ($item in (Get-Acl -LiteralPath $path).Access) {
        if ($item.AccessControlType -eq 'Allow' -and $item.IdentityReference.Translate([Security.Principal.SecurityIdentifier]).Value -ne $sid) { throw 'Permissions' }
    }
    $secure = ConvertTo-SecureString -String ([IO.File]::ReadAllText($path))
    try { if (!(Test-CathedralKey $secure)) { throw 'Missing' } } finally { $secure.Dispose() }
    Write-Output 'OK  Current-user DPAPI decryption and private folder permissions.'
} catch {
    Write-Output 'Credential unavailable or permissions invalid. Run setup_elevenlabs.ps1 locally.'
    exit 1
}
if ($CheckTLS) {
    try {
        $tcp = [Net.Sockets.TcpClient]::new('api.elevenlabs.io',443)
        $stream = [Net.Security.SslStream]::new($tcp.GetStream(),$false)
        $stream.AuthenticateAsClient('api.elevenlabs.io')
        Write-Output 'OK  api.elevenlabs.io certificate and TLS handshake. No HTTP request sent.'
    } catch {
        Write-Output 'TLS connection failed. No key or sound request sent.'
        exit 1
    } finally {
        if ($stream) { $stream.Dispose() }
        if ($tcp) { $tcp.Dispose() }
    }
}
Write-Output 'Authentication is verified only by the first authorized sound. This check consumes no credits.'
