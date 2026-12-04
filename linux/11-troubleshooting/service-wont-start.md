# Service Won't Start

```bash
systemctl status myservice -l
journalctl -u myservice -b --no-pager | tail -50
sudo systemctl cat myservice                  # effective unit file
systemd-analyze verify /etc/systemd/system/myservice.service
```

## Checklist
1. **Config syntax:** `nginx -t`, `apachectl configtest`, `sshd -t`, `named-checkconf`.
2. **Port in use:** `sudo ss -tlnp | grep :80`.
3. **Permissions/ownership:** can the service user read config & write its dirs?
4. **SELinux/AppArmor:** `sudo ausearch -m avc -ts recent`, `aa-status`.
5. **Dependencies:** `systemctl list-dependencies myservice`.
6. **Disk/memory:** full disk or OOM kill?
7. **Start-limit hit:** `systemctl reset-failed myservice`.
8. **Run manually** as the service user to see the raw error:
   `sudo -u myuser /path/to/binary --config /etc/myapp.conf`
