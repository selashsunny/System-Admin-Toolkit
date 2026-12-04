<#
.SYNOPSIS  List responding hosts in a /24 you own.
.EXAMPLE   .\Ping-Sweep.ps1 -Subnet 192.168.1
#>
param([Parameter(Mandatory)][string]$Subnet)
$ips = 1..254 | ForEach-Object { "$Subnet.$_" }
$ips | ForEach-Object -ThrottleLimit 50 -Parallel {
    if (Test-Connection $_ -Count 1 -TimeoutSeconds 1 -Quiet) { "$_ is up" }
}   # requires PowerShell 7+
