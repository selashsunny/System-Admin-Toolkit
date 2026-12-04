<#
.SYNOPSIS  Summarize failed logons (Event 4625) by account and source IP.
.EXAMPLE   .\Failed-Logons.ps1 -Hours 24
#>
#Requires -RunAsAdministrator
param([int]$Hours = 24)
$events = Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625; StartTime=(Get-Date).AddHours(-$Hours)} -ErrorAction SilentlyContinue
if (-not $events) { 'No failed logons found.'; return }

$rows = foreach ($e in $events) {
    $x = [xml]$e.ToXml()
    $d = @{}; $x.Event.EventData.Data | ForEach-Object { $d[$_.Name] = $_.'#text' }
    [pscustomobject]@{ Time = $e.TimeCreated; Account = $d['TargetUserName']; SourceIP = $d['IpAddress']; LogonType = $d['LogonType'] }
}
"Total failures: $($rows.Count)"
"`nTop accounts:";  $rows | Group-Object Account  | Sort-Object Count -Descending | Select-Object -First 10 Count, Name | Format-Table -AutoSize
"Top source IPs:"; $rows | Group-Object SourceIP | Sort-Object Count -Descending | Select-Object -First 10 Count, Name | Format-Table -AutoSize
