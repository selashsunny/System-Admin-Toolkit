<#
.SYNOPSIS  Register a daily scheduled task that runs a PowerShell script as SYSTEM.
.EXAMPLE   .\Register-DailyTask.ps1 -Name NightlyBackup -ScriptPath C:\Scripts\Backup.ps1 -At 02:30
#>
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Name,
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$ScriptPath,
    [string]$At = '02:30'
)
$exe = (Get-Command pwsh.exe -ErrorAction SilentlyContinue).Source
if (-not $exe) { $exe = 'powershell.exe' }
$action    = New-ScheduledTaskAction -Execute $exe -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$ScriptPath`""
$trigger   = New-ScheduledTaskTrigger -Daily -At $At
$principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -RunLevel Highest
$settings  = New-ScheduledTaskSettingsSet -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Hours 2)
if ($PSCmdlet.ShouldProcess($Name, 'Register scheduled task')) {
    Register-ScheduledTask -TaskName $Name -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force
}
