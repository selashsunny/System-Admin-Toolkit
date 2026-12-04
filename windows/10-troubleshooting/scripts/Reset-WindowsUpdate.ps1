<#
.SYNOPSIS  Reset Windows Update cache (fixes many stuck-update problems).
.EXAMPLE   .\Reset-WindowsUpdate.ps1 -WhatIf
#>
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess)]
param()
$svcs = 'wuauserv','bits','cryptsvc','msiserver'
if ($PSCmdlet.ShouldProcess('Windows Update', 'Reset cache')) {
    $svcs | ForEach-Object { Stop-Service $_ -Force -ErrorAction SilentlyContinue }
    $stamp = Get-Date -Format yyyyMMddHHmmss
    Rename-Item "$env:SystemRoot\SoftwareDistribution" "SoftwareDistribution.old.$stamp" -ErrorAction SilentlyContinue
    Rename-Item "$env:SystemRoot\System32\catroot2"    "catroot2.old.$stamp"             -ErrorAction SilentlyContinue
    $svcs | ForEach-Object { Start-Service $_ -ErrorAction SilentlyContinue }
    'Done. Run Windows Update again (and DISM /Online /Cleanup-Image /RestoreHealth if it persists).'
}
