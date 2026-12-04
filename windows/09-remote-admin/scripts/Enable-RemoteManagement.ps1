<#
.SYNOPSIS  Enable PowerShell remoting and (optionally) Remote Desktop on this machine.
.EXAMPLE   .\Enable-RemoteManagement.ps1 -EnableRdp -RdpAllowedFrom 10.0.0.0/24
#>
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess)]
param([switch]$EnableRdp, [string]$RdpAllowedFrom = 'LocalSubnet')

if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, 'Enable PowerShell remoting')) { Enable-PSRemoting -Force -SkipNetworkProfileCheck }
if ($EnableRdp -and $PSCmdlet.ShouldProcess($env:COMPUTERNAME, 'Enable RDP with NLA')) {
    Set-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -Name fDenyTSConnections -Value 0
    Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name UserAuthentication -Value 1
    Enable-NetFirewallRule -DisplayGroup 'Remote Desktop'
    Get-NetFirewallRule -DisplayGroup 'Remote Desktop' | Set-NetFirewallRule -RemoteAddress $RdpAllowedFrom
}
