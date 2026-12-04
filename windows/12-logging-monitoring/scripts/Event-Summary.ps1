<#
.SYNOPSIS  Summarize critical/error/warning events from System and Application logs.
.EXAMPLE   .\Event-Summary.ps1 -Hours 24
#>
param([int]$Hours = 24)
foreach ($log in 'System','Application') {
    "`n=== $log (last $Hours h) ==="
    Get-WinEvent -FilterHashtable @{LogName=$log; Level=1,2,3; StartTime=(Get-Date).AddHours(-$Hours)} -ErrorAction SilentlyContinue |
        Group-Object ProviderName, Id, LevelDisplayName | Sort-Object Count -Descending | Select-Object -First 10 Count, Name | Format-Table -AutoSize
}
