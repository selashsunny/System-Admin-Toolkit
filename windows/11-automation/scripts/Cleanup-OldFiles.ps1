<#
.SYNOPSIS  Delete files older than N days from a folder. Preview with -WhatIf.
.EXAMPLE   .\Cleanup-OldFiles.ps1 -Path C:\Temp -Days 30 -WhatIf
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param([Parameter(Mandatory)][ValidateScript({ Test-Path $_ })][string]$Path, [int]$Days = 30)
$cutoff = (Get-Date).AddDays(-$Days)
Get-ChildItem $Path -File -Recurse -ErrorAction SilentlyContinue | Where-Object LastWriteTime -lt $cutoff | ForEach-Object {
    if ($PSCmdlet.ShouldProcess($_.FullName, 'Delete')) { Remove-Item -LiteralPath $_.FullName -Force }
}
