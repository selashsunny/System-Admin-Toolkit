<#
.SYNOPSIS  Show who has what access on a folder (and optionally its direct subfolders).
.EXAMPLE   .\Folder-Permissions-Report.ps1 -Path D:\Data -IncludeSubfolders
#>
param([Parameter(Mandatory)][string]$Path, [switch]$IncludeSubfolders)
$targets = @(Get-Item $Path)
if ($IncludeSubfolders) { $targets += Get-ChildItem $Path -Directory }
foreach ($t in $targets) {
    (Get-Acl $t.FullName).Access | Select-Object @{n='Folder';e={$t.FullName}}, IdentityReference, FileSystemRights, AccessControlType, IsInherited
} | Format-Table -AutoSize
