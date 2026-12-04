# 🌍 Web Servers, TLS & Databases

## Level: Intermediate

### Nginx
```bash
sudo apt install nginx            # or: sudo dnf install nginx
sudo nginx -t && sudo systemctl reload nginx
```
Config files: `/etc/nginx/nginx.conf`, `/etc/nginx/sites-available/` (symlink into `sites-enabled/`).
Sample reverse proxy + static site: [`scripts/nginx-site.conf`](scripts/nginx-site.conf)

### Apache
```bash
sudo apt install apache2
sudo a2ensite mysite ; sudo a2enmod rewrite ssl ; sudo apachectl configtest
sudo systemctl reload apache2
```

### HTTPS with Let's Encrypt
```bash
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d example.com -d www.example.com
sudo certbot renew --dry-run          # renewals run via systemd timer
```

### Check certificates
```bash
echo | openssl s_client -connect example.com:443 -servername example.com 2>/dev/null | openssl x509 -noout -dates -subject -issuer
```
Script: [`scripts/cert-expiry-check.sh`](scripts/cert-expiry-check.sh)

### Databases (quick start)
```bash
sudo apt install mariadb-server && sudo mysql_secure_installation
sudo apt install postgresql
sudo -u postgres psql -c "CREATE USER app WITH PASSWORD 'change-me';"
mysqldump -u root -p dbname | gzip > dbname-$(date +%F).sql.gz
pg_dump -U app dbname | gzip > dbname-$(date +%F).sql.gz
```

### Troubleshooting web issues
| Symptom | Check |
|---------|-------|
| 502 Bad Gateway | Upstream app down: `systemctl status`, nginx `error.log` |
| 403 Forbidden | File permissions, SELinux context, `autoindex` |
| 404 | `root`/`alias` path, `try_files` |
| 504 Timeout | Slow upstream, `proxy_read_timeout` |
| Cert warnings | Expired cert, wrong name, missing chain |

Logs: `/var/log/nginx/error.log`, `access.log`.
