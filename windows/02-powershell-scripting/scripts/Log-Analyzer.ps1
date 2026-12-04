<#
.SYNOPSIS  Count ERROR/WARN lines and show the most frequent messages in a log file.
.EXAMPLE   .\Log-Analyzer.ps1 -Path C:\logs\app.log
#>
[CmdletBinding()]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$Path)

$lines = Get-Content -LiteralPath $Path
"Total lines : $($lines.Count)"
"ERROR lines : $(($lines | Select-String -Pattern 'ERROR').Count)"
"WARN lines  : $(($lines | Select-String -Pattern 'WARN').Count)"
""
"Top 10 repeated ERROR messages:"
$lines | Select-String 'ERROR' |
    ForEach-Object { ($_.Line -replace '^\S+\s+\S+\s+', '') } |
    Group-Object | Sort-Object Count -Descending | Select-Object -First 10 Count, Name | Format-Table -AutoSize -Wrap
