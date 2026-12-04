<#
.SYNOPSIS  Gateway -> internet -> DNS -> HTTPS checks.
.EXAMPLE   .\Net-Diagnose.ps1 -TargetHost example.com
#>
[CmdletBinding()]
param([string]$TargetHost = 'example.com')

function Pass($m) { Write-Host "[ OK ] $m" -ForegroundColor Green }
function Fail($m) { Write-Host "[FAIL] $m" -ForegroundColor Red }

$gw = (Get-NetRoute -DestinationPrefix '0.0.0.0/0' | Sort-Object RouteMetric | Select-Object -First 1).NextHop
if (-not $gw) { Fail 'No default gateway' }
else {
    Pass "Default gateway $gw"
    if (Test-Connection $gw -Count 2 -Quiet) { Pass 'Gateway reachable' } else { Fail 'Gateway unreachable' }
}
if (Test-Connection 1.1.1.1 -Count 2 -Quiet) { Pass 'Internet by IP (1.1.1.1)' } else { Fail 'No internet by IP' }
try   { $r = Resolve-DnsName $TargetHost -ErrorAction Stop | Select-Object -First 1; Pass "DNS $TargetHost -> $($r.IPAddress)" }
catch { Fail "DNS cannot resolve $TargetHost" }
$t = Test-NetConnection $TargetHost -Port 443 -WarningAction SilentlyContinue
if ($t.TcpTestSucceeded) { Pass "TCP 443 to $TargetHost open" } else { Fail "TCP 443 to $TargetHost blocked/closed" }
