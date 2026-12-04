<#
.SYNOPSIS  READ-ONLY local account review.
#>
"== Local users =="
Get-LocalUser | Select-Object Name, Enabled, PasswordRequired, PasswordLastSet, LastLogon | Format-Table -AutoSize
"== Administrators group =="
Get-LocalGroupMember -Group Administrators | Format-Table Name, ObjectClass -AutoSize
"== Enabled accounts with no password required =="
Get-LocalUser | Where-Object { $_.Enabled -and -not $_.PasswordRequired } | Select-Object Name
"== Currently logged-on sessions =="
quser 2>$null
