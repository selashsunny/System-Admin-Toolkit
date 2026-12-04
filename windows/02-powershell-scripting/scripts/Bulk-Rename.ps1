<#
.SYNOPSIS  Replace text in file names. Use -WhatIf to preview.
.EXAMPLE   .\Bulk-Rename.ps1 -Path C:\Photos -Old "IMG_" -New "Trip_" -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Path,
    [Parameter(Mandatory)][string]$Old,
    [Parameter(Mandatory)][string]$New
)
Get-ChildItem -Path $Path -File | Where-Object { $_.Name -like "*$Old*" } | ForEach-Object {
    $newName = $_.Name.Replace($Old, $New)
    if ($PSCmdlet.ShouldProcess($_.FullName, "Rename to $newName")) {
        Rename-Item -LiteralPath $_.FullName -NewName $newName
    }
}
