function Test-CathedralKey([Security.SecureString]$Value) {
    # Reject truncated dashboard previews, labels, whitespace and pasted links locally.
    if ($Value.Length -lt 32 -or $Value.Length -ge 512) { return $false }
    $mem = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($Value)
    try {
        $modern = $true
        $legacy = $Value.Length -eq 32
        for ($i=0; $i -lt $Value.Length; $i++) {
            $c = [int][Runtime.InteropServices.Marshal]::ReadInt16($mem,$i*2)
            if ($i -lt 3 -and $c -ne @(115,107,95)[$i]) { $modern=$false }
            $digit = $c -ge 48 -and $c -le 57
            if (!$digit -and !($c -ge 65 -and $c -le 70) -and !($c -ge 97 -and $c -le 102)) { $legacy=$false }
            if (!$digit -and !($c -ge 65 -and $c -le 90) -and !($c -ge 97 -and $c -le 122) -and $c -notin 45,95) { return $false }
        }
        return $modern -or $legacy
    } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($mem) }
}
