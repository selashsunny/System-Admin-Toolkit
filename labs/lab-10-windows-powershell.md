# Lab 10 - Windows PowerShell Admin 🟡
**Time:** 60 min · **Needs:** Windows 10/11/Server VM, elevated PowerShell

## Steps
1. **Discover:** `Get-Command *net*`, `Get-Help Get-Service -Examples`, run [`System-Info.ps1`](../windows/01-system-administration/scripts/System-Info.ps1).
2. **Services:** stop and start `Spooler`; set its startup type; list automatic services that are stopped.
3. **Users:** run [`Bulk-Add-Users.ps1`](../windows/08-users-permissions/scripts/Bulk-Add-Users.ps1) with `-WhatIf`, then for real with a 2-line CSV.
4. **Permissions:** make `C:\Lab\Shared`, grant `Modify` to a local group with `icacls`, verify with `Get-Acl`.
5. **Network:** `Test-NetConnection example.com -Port 443`; run [`Net-Diagnose.ps1`](../windows/03-networking/scripts/Net-Diagnose.ps1).
6. **Firewall:** create a rule that blocks outbound TCP 8888, test with a local listener.
7. **Schedule:** register a daily task using [`Register-DailyTask.ps1`](../windows/11-automation/scripts/Register-DailyTask.ps1).
8. **Logs:** run [`Failed-Logons.ps1`](../windows/04-security/scripts/Failed-Logons.ps1) after intentionally mistyping a password twice.

## Verify
You can show each result with a one-line PowerShell command.

## Cleanup
Remove the test users/groups/rules/tasks, delete `C:\Lab`.

## Challenge
Write a script that outputs an HTML report (`ConvertTo-Html`) of disk, services and top processes.
