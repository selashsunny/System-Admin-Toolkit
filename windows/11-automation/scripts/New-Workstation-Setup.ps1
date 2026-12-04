<#
.SYNOPSIS  Baseline for a new Windows machine: tools, privacy-friendly defaults, firewall on.
.EXAMPLE   .\New-Workstation-Setup.ps1 -ComputerName WS-001 -WhatIf
#>
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess)]
param([string]$ComputerName)

if ($ComputerName -and $PSCmdlet.ShouldProcess($ComputerName, 'Rename computer')) { Rename-Computer -NewName $ComputerName -Force }
if ($PSCmdlet.ShouldProcess('Firewall', 'Enable all profiles')) { Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True }
if ($PSCmdlet.ShouldProcess('SMB1', 'Disable'))  { Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -NoRestart -ErrorAction SilentlyContinue | Out-Null }
if ($PSCmdlet.ShouldProcess('Explorer', 'Show file extensions + hidden files')) {
    $k = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
    Set-ItemProperty $k HideFileExt 0 ; Set-ItemProperty $k Hidden 1
}
foreach ($id in 'Git.Git','Microsoft.PowerShell','Microsoft.VisualStudioCode','7zip.7zip') {
    if ($PSCmdlet.ShouldProcess($id, 'winget install')) { winget install --id $id -e --accept-package-agreements --accept-source-agreements }
}
'Baseline applied. Reboot recommended.'
