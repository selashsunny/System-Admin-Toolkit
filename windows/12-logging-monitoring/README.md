# 📊 Windows Logging & Monitoring

## Level: Intermediate → Pro

### Event logs
```powershell
Get-WinEvent -ListLog * | Where RecordCount -gt 0 | Sort RecordCount -desc | Select -First 10 LogName, RecordCount
Get-WinEvent -LogName System -MaxEvents 20
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4624,4625; StartTime=(Get-Date).AddHours(-1)}
Get-WinEvent -FilterXPath "*[System[(EventID=7036)]]" -LogName System -MaxEvents 5
wevtutil qe System /c:5 /rd:true /f:text
wevtutil epl Security C:\logs\security.evtx            # export
Limit-EventLog -LogName Application -MaximumSize 100MB  # classic logs
```

### Key event IDs
| ID | Meaning |
|----|---------|
| 4624 / 4625 | Logon success / failure |
| 4634 / 4647 | Logoff |
| 4672 | Special privileges assigned |
| 4720 / 4726 | User created / deleted |
| 4732 | Member added to local group |
| 4740 | Account locked out |
| 7036 | Service state change |
| 7045 | New service installed |
| 1102 | Audit log cleared (suspicious!) |
| 41 | Kernel-Power unexpected reboot |

### Performance counters
```powershell
Get-Counter '\Processor(_Total)\% Processor Time' -SampleInterval 2 -MaxSamples 5
Get-Counter '\Memory\Available MBytes','\PhysicalDisk(_Total)\% Disk Time'
Get-Counter -ListSet * | Select -First 20 CounterSetName
```
Tools: `perfmon`, Resource Monitor (`resmon`), Task Manager, Sysinternals.

### Auditing
Enable via Local Security Policy / GPO: *Advanced Audit Policy Configuration*. Turn on Process Creation auditing + command line logging, PowerShell Script Block Logging and Transcription for security visibility.

### Centralized logging
Windows Event Forwarding (WEF/WEC), Sysmon + SIEM (Splunk, Elastic, Sentinel, Wazuh), Grafana Loki + Promtail, Zabbix / PRTG / Nagios agents, Prometheus `windows_exporter` + Grafana.

### Scripts
- [`scripts/Event-Summary.ps1`](scripts/Event-Summary.ps1) - errors/warnings summary for a time window
- [`scripts/Perf-Snapshot.ps1`](scripts/Perf-Snapshot.ps1) - quick performance sample
