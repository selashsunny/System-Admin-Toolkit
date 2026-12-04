# Cannot SSH In

```bash
ssh -vvv user@host        # read the last lines carefully
```

| Message | Cause | Fix |
|---------|-------|-----|
| Connection timed out | Network, firewall, wrong IP | `ping`, `nc -zv host 22`, cloud security group |
| Connection refused | sshd not running / wrong port | Console: `systemctl status sshd`, `ss -tlnp \| grep ssh` |
| Permission denied (publickey) | Key not authorized/perm | Check `~/.ssh` 700, `authorized_keys` 600, home dir not group-writable |
| Permission denied (password) | Wrong pass / password auth disabled | Check `PasswordAuthentication` |
| Host key verification failed | Server reinstalled | `ssh-keygen -R host` (verify it's legitimate!) |
| Too many authentication failures | Agent offers many keys | `ssh -o IdentitiesOnly=yes -i key host` |
| Banned after tries | fail2ban | `fail2ban-client set sshd unbanip IP` |

## Server-side checks
```bash
sudo sshd -t                                  # config syntax
sudo journalctl -u ssh -u sshd -n 50
sudo tail -f /var/log/auth.log                # or /var/log/secure
getenforce ; sudo restorecon -Rv ~/.ssh       # SELinux contexts
```
If you edit `sshd_config`, keep an existing session open until verified.
