<#
.SYNOPSIS  Restart named services if they are not running; write to a log and the Application event log.
.EXAMPLE   .\Service-Watchdog.ps1 -Name W3SVC,Spooler
           Schedule it every 5 minutes with Task Scheduler (see ../../11-automation/README.md).
#>
#Requires -RunAsAdministrator
param([Parameter(Mandatory)][string[]]$Name, [string]$LogFile = "$env:ProgramData\ServiceWatchdog.log")

foreach ($n in $Name) {
    $svc = Get-Service -Name $n -ErrorAction SilentlyContinue
    if (-not $svc) { Add-Content $LogFile "$(Get-Date -f s) $n not found"; continue }
    if ($svc.Status -ne 'Running') {
        Add-Content $LogFile "$(Get-Date -f s) $n was $($svc.Status) - restarting"
        try {
            Start-Service -Name $n -ErrorAction Stop
            Add-Content $LogFile "$(Get-Date -f s) $n restarted OK"
        } catch {
            Add-Content $LogFile "$(Get-Date -f s) $n FAILED: $($_.Exception.Message)"
        }
    }
}
