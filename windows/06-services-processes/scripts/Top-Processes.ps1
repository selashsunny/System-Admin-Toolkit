<#
.SYNOPSIS  Top N processes by CPU time and by memory.
.EXAMPLE   .\Top-Processes.ps1 -Count 10
#>
param([int]$Count = 10)
"== Top $Count by CPU time =="
Get-Process | Sort-Object CPU -Descending | Select-Object -First $Count Id, ProcessName, @{n='CPU(s)';e={[math]::Round($_.CPU,1)}}, @{n='MB';e={[math]::Round($_.WorkingSet64/1MB)}} | Format-Table -AutoSize
"== Top $Count by memory =="
Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First $Count Id, ProcessName, @{n='MB';e={[math]::Round($_.WorkingSet64/1MB)}} | Format-Table -AutoSize
