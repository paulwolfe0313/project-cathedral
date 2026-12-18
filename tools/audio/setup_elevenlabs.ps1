#requires -Version 5.1
# The local dialog never inspects the clipboard or exposes the Password property.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
if ([Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') { throw 'Use Windows PowerShell with -STA.' }
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName System.Security

. "$PSScriptRoot\credential_format.ps1"

function Save-CathedralCredential([Security.SecureString]$Value) {
    if ($Value.Length -lt 12) { throw 'Incomplete credential' }
    $dir = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'ProjectCathedral\Credentials'
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User
    $acl = [Security.AccessControl.DirectorySecurity]::new()
    $acl.SetAccessRuleProtection($true,$false)
    $acl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new(
        $sid,'FullControl','ContainerInherit,ObjectInherit','None','Allow'))
    $null = [IO.Directory]::CreateDirectory($dir,$acl)
    if (([IO.File]::GetAttributes($dir) -band [IO.FileAttributes]::ReparsePoint) -ne 0) { throw 'Unsafe folder' }
    [IO.Directory]::SetAccessControl($dir,$acl)
    $dest = Join-Path $dir 'elevenlabs.dpapi'
    $tmp = Join-Path $dir ([guid]::NewGuid().ToString('N') + '.new')
    try {
        # No -Key means Windows DPAPI, bound to this user and machine.
        $sealed = ConvertFrom-SecureString -SecureString $Value
        [IO.File]::WriteAllText($tmp,$sealed,[Text.Encoding]::ASCII)
        $verify = ConvertTo-SecureString -String ([IO.File]::ReadAllText($tmp))
        try {
            if ($verify.Length -ne $Value.Length) { throw 'Verification failed' }
        } finally { $verify.Dispose() }
        if ([IO.File]::Exists($dest)) {
            if (([IO.File]::GetAttributes($dest) -band [IO.FileAttributes]::ReparsePoint) -ne 0) { throw 'Unsafe destination' }
            $prior = $tmp + '.previous'
            [IO.File]::Replace($tmp,$dest,$prior)
            [IO.File]::Delete($prior)
        } else {
            [IO.File]::Move($tmp,$dest)
        }
    } finally {
        if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) }
    }
}

[xml]$markup = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
 Title="Project Cathedral | ElevenLabs credential" Width="525" Height="324"
 WindowStartupLocation="CenterScreen" ResizeMode="NoResize" Topmost="True"
 Background="#101522" Foreground="#FAE7C5" FontFamily="Segoe UI">
 <StackPanel Margin="26,18">
  <TextBlock Text="PROJECT CATHEDRAL    /    AUDIO" Foreground="#D3A567" FontSize="12"/>
  <TextBlock Text="Save your ElevenLabs key" FontFamily="Georgia" FontSize="23" Margin="0,8,0,10"/>
  <TextBlock Text="Paste the key below. Windows will encrypt it for this account. Saving here makes no network request." TextWrapping="Wrap" FontSize="14" Foreground="#CFD8DF"/>
  <PasswordBox Name="Secret" MaxLength="512" Padding="7" FontSize="16" Margin="0,14,0,3" Background="#070C15" Foreground="#FAE7C5" BorderBrush="#BB9259" AutomationProperties.Name="ElevenLabs API key"/>
  <TextBlock Name="Status" Text="Paste the full secret shown at creation. Enable Sound Effects access." TextWrapping="Wrap" Foreground="#81D7C6" Height="38" FontSize="13"/>
  <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
   <Button Name="Dismiss" IsCancel="True" Content="Cancel" Width="100" Height="33" Margin="0,0,10,0"/>
   <Button Name="Store" IsDefault="True" Content="Save" Width="108" Height="33" Background="#E2B371"/>
  </StackPanel>
 </StackPanel>
</Window>
'@
$dialog = [Windows.Markup.XamlReader]::Load([Xml.XmlNodeReader]::new($markup))
$inputBox = $dialog.FindName('Secret')
$message = $dialog.FindName('Status')
$dialog.Add_ContentRendered({ $null = $inputBox.Focus() })
$dialog.FindName('Dismiss').Add_Click({ $dialog.DialogResult = $false })
$dialog.FindName('Store').Add_Click({
    $secret = $inputBox.SecurePassword
    try {
        if (!(Test-CathedralKey $secret)) {
            $message.Text = 'Enter the full secret key from ElevenLabs. Masked previews, key names and links cannot be used.'
            return
        }
        Save-CathedralCredential $secret
        $inputBox.Clear()
        $dialog.DialogResult = $true
    } catch {
        $message.Text = 'Windows could not save this credential. Check the local folder permissions.'
    } finally { $secret.Dispose() }
})
try {
    if ($dialog.ShowDialog() -ne $true) { exit 2 }
} finally { $inputBox.Clear() }
