<#
.SYNOPSIS  Test TCP reachability of host:port pairs.
.EXAMPLE   .\Port-Check.ps1 example.com:443 10.0.0.5:3389
#>
param([Parameter(Mandatory, ValueFromRemainingArguments)][string[]]$Targets)
foreach ($t in $Targets) {
    $h, $p = $t -split ':'
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $iar = $client.BeginConnect($h, [int]$p, $null, $null)
        if ($iar.AsyncWaitHandle.WaitOne(3000) -and $client.Connected) { "OPEN    $t" } else { "CLOSED  $t" }
    } catch { "CLOSED  $t" } finally { $client.Close() }
}
