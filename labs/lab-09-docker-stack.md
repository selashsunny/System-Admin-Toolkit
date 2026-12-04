# Lab 09 - Docker App Stack 🟡
**Time:** 60 min · **Needs:** Docker + Compose

## Steps
1. Run a container: `docker run -d --name web -p 8080:80 nginx` → `curl localhost:8080` → `docker logs web`.
2. Build your own image:
   ```bash
   mkdir app && cd app
   echo '<h1>My Docker App</h1>' > index.html
   printf 'FROM nginx:stable-alpine\nCOPY index.html /usr/share/nginx/html/\n' > Dockerfile
   docker build -t myapp:1 . && docker run -d -p 8081:80 myapp:1
   ```
3. Persist data: run `postgres:16` with a named volume; stop/remove the container, start a new one with the same volume - data survives.
4. Use [`docker-compose.example.yml`](../linux/10-docker-containers/scripts/docker-compose.example.yml) - adapt it to run `nginx` + `postgres`; create a `.env` with `DB_PASSWORD`.
5. Inspect: `docker compose ps`, `docker stats --no-stream`, `docker exec -it <db> psql -U app`.
6. Clean up with [`docker-cleanup.sh`](../linux/10-docker-containers/scripts/docker-cleanup.sh).

## Verify
Stack comes up with one command, DB data survives `docker compose down` (without `-v`).

## Challenge
Add a healthcheck and `restart: unless-stopped`; scan your image with `trivy image myapp:1`.
