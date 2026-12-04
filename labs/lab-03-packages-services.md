# Lab 03 - Packages & Services 🟢
**Time:** 30 min · **Needs:** Ubuntu/Debian VM (RHEL: swap `apt` for `dnf`)

## Steps
1. Update and install:
   ```bash
   sudo apt update && sudo apt install -y nginx curl
   apt show nginx ; dpkg -L nginx | head
   ```
2. Check the service: `systemctl status nginx`, `ss -tlnp | grep :80`, `curl -I localhost`.
3. Change the page: `echo "<h1>Hello Lab 03</h1>" | sudo tee /var/www/html/index.html` then `curl localhost`.
4. Break and fix: add `junk` to `/etc/nginx/nginx.conf`, run `sudo nginx -t`, read the error, `sudo systemctl reload nginx` (fails), revert, reload.
5. Logs: `sudo tail /var/log/nginx/access.log`, `journalctl -u nginx -n 20`.
6. Lifecycle: `sudo systemctl stop nginx`, `disable`, `enable --now`, `systemctl is-enabled nginx`.
7. Remove: `sudo apt remove nginx` vs `sudo apt purge nginx`; `apt autoremove`.

## Verify
`curl localhost` returns your page after step 3 and after you repair the config.

## Challenge
Install a service from a `.deb` file with `dpkg -i`, then fix missing dependencies with `apt -f install`.
