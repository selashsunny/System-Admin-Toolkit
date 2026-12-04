<#
.SYNOPSIS  Gather system state + recent logs into a zip on the Desktop.
           Review the archive for sensitive data before sharing.
#>
#Requires -RunAsAdministrator
$out = Join-Path $env:TEMP ("diag-{0}-{1:yyyyMMdd-HHmmss}" -f $env:COMPUTERNAME, (Get-Date))
New-Item -ItemType Directory -Path $out | Out-Null

systeminfo                     | Out-File "$out\systeminfo.txt"
ipconfig /all                  | Out-File "$out\ipconfig.txt"
Get-NetTCPConnection           | Out-File "$out\tcp-connections.txt"
Get-Process | Sort CPU -desc   | Out-File "$out\processes.txt"
Get-Service                    | Out-File "$out\services.txt"
Get-Volume                     | Out-File "$out\volumes.txt"
Get-HotFix                     | Out-File "$out\hotfixes.txt"
Get-WinEvent -FilterHashtable @{LogName='System'; Level=1,2,3; StartTime=(Get-Date).AddDays(-2)} -MaxEvents 500 -ErrorAction SilentlyContinue |
    Select TimeCreated, Id, LevelDisplayName, ProviderName, Message | Export-Csv "$out\system-events.csv" -NoTypeInformation
Get-WinEvent -FilterHashtable @{LogName='Application'; Level=1,2; StartTime=(Get-Date).AddDays(-2)} -MaxEvents 500 -ErrorAction SilentlyContinue |
    Select TimeCreated, Id, LevelDisplayName, ProviderName, Message | Export-Csv "$out\app-events.csv" -NoTypeInformation

$zip = Join-Path ([Environment]::GetFolderPath('Desktop')) "$(Split-Path $out -Leaf).zip"
Compress-Archive -Path "$out\*" -DestinationPath $zip
Remove-Item $out -Recurse -Force
"Diagnostics saved to $zip"
