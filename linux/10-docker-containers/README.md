# 🐳 Docker & Containers

## Level: Beginner → Advanced

### Install (Ubuntu quick path)
```bash
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker $USER && newgrp docker
docker run hello-world
```

### Core concepts
**Image** = blueprint · **Container** = running instance · **Volume** = persistent data · **Network** = container connectivity · **Registry** = image store.

### Everyday commands
```bash
docker ps -a ; docker images
docker run -d --name web -p 8080:80 nginx
docker logs -f web
docker exec -it web bash
docker stop web && docker rm web
docker pull ubuntu:24.04
docker build -t myapp:1.0 .
docker inspect web ; docker stats
docker cp web:/etc/nginx/nginx.conf .
```

### Volumes & networks
```bash
docker volume create data
docker run -d -v data:/var/lib/mysql mysql:8
docker run -v "$PWD":/app -w /app node:20 npm test    # bind mount
docker network create appnet
docker run -d --network appnet --name db postgres:16
```

### Dockerfile best practices
See [`scripts/Dockerfile.example`](scripts/Dockerfile.example): small base image, multi-stage build, non-root user, pinned versions, `.dockerignore`.

### Docker Compose
See [`scripts/docker-compose.example.yml`](scripts/docker-compose.example.yml).
```bash
docker compose up -d
docker compose ps ; docker compose logs -f
docker compose down            # add -v to remove volumes
```

### Cleanup
```bash
docker system df
docker system prune            # stopped containers, dangling images
docker system prune -a --volumes   # ⚠️ aggressive
```

### Security
- Don't run as root inside containers; drop capabilities (`--cap-drop ALL`)
- Never put secrets in images; use env files / Docker secrets
- Scan images: `docker scout cves image` or `trivy image image`
- Avoid `--privileged` and mounting `/var/run/docker.sock`
- Pin image digests for production

### Troubleshooting
| Problem | Check |
|---------|-------|
| Container exits immediately | `docker logs`, `docker inspect --format '{{.State.ExitCode}}'` |
| Port unreachable | `docker port`, host firewall, app binding to `0.0.0.0` |
| Disk full | `docker system df`, prune |
| Permission denied on bind mount | UID/GID mismatch, SELinux `:Z` label |
| DNS fails in container | `/etc/docker/daemon.json` dns setting |

### Beyond Docker
Podman (daemonless, rootless), containerd, Kubernetes (`kubectl`, `kind`, `minikube`), Helm.

### Scripts
- [`scripts/docker-cleanup.sh`](scripts/docker-cleanup.sh) - safe cleanup with report
- [`scripts/container-health.sh`](scripts/container-health.sh) - find unhealthy/restarting containers
