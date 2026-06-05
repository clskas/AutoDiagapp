# AutoDiag — Deployment & CI/CD

This document describes GitHub Actions pipelines, required secrets, VPS setup, and mobile production configuration.

## Branch strategy

| Branch | CI | CD |
|--------|----|----|
| `develop` | Lint, tests, Docker smoke build | No deploy |
| `main` | Same as above on PRs | Push backend image to GHCR, build APK artifact, optional VPS deploy |
| Tags `v*` | — | Same CD as `main` (image tagged with version) |

## Workflows

| Workflow | File | Triggers |
|----------|------|----------|
| **CI** | [`.github/workflows/ci.yml`](../.github/workflows/ci.yml) | Push / PR to `main` or `develop` |
| **Deploy** | [`.github/workflows/deploy.yml`](../.github/workflows/deploy.yml) | Push to `main`, version tags `v*`, manual `workflow_dispatch` |

### CI jobs

- **Backend** (`backend/`): `ruff check`, `pytest`, Docker build smoke test
- **Mobile** (`auto_diag/`): `flutter analyze`, `flutter test`

### Deploy jobs (push to `main`)

1. **build-and-push-backend** — multi-stage image → `ghcr.io/<owner>/<repo>/backend`
2. **build-mobile-apk** — release APK uploaded as GitHub Actions artifact (`autodiag-android-apk`)
3. **deploy-vps** — only when repository variable `ENABLE_VPS_DEPLOY` = `true` and `production` environment secrets are set

## GitHub repository secrets

Configure under **Settings → Secrets and variables → Actions**.

### VPS deploy (environment: `production`)

| Secret | Description |
|--------|-------------|
| `DEPLOY_HOST` | VPS hostname or IP |
| `DEPLOY_USER` | SSH user (e.g. `deploy`) |
| `DEPLOY_SSH_KEY` | Private key (PEM), full key including headers |
| `DEPLOY_PATH` | Absolute path on server containing `docker-compose.prod.yml` and `.env` |
| `GHCR_DEPLOY_TOKEN` | PAT with `read:packages` to pull private images on the VPS |

`GITHUB_TOKEN` is used automatically in the workflow to **push** images; the VPS needs `GHCR_DEPLOY_TOKEN` (or a public package) to **pull**.

### Repository variables

| Variable | Value | Purpose |
|----------|-------|---------|
| `ENABLE_VPS_DEPLOY` | `true` | Enables the SSH deploy job (leave unset until VPS is ready) |

### Optional (not wired in workflow yet)

| Secret | Use case |
|--------|----------|
| Docker Hub credentials | If you prefer Docker Hub instead of GHCR |
| `FCM_SERVER_KEY` / Firebase service account | Push notifications (configure in Flutter / Firebase console) |

## GitHub environment: `production`

1. **Settings → Environments → New environment** → `production`
2. Add the VPS secrets above to the environment (not only repo-level).
3. Recommended protection rules:
   - Required reviewers for deploy (optional)
   - Deployment branches: `main` only
   - Wait timer before deploy (optional)

## VPS setup (Ubuntu)

### 1. Prerequisites

```bash
sudo apt update && sudo apt install -y docker.io docker-compose-plugin
sudo usermod -aG docker $USER
```

### 2. Deploy directory

```bash
sudo mkdir -p /opt/autodiag && sudo chown $USER:$USER /opt/autodiag
cd /opt/autodiag
```

Copy from the repo (or clone):

- `docker-compose.prod.yml`
- `deploy/nginx.conf`
- `.env` (from `backend/.env.example`, filled with production values)

Example `.env` on the server:

```env
POSTGRES_USER=autodiag
POSTGRES_PASSWORD=<strong-password>
POSTGRES_DB=autodiag
SECRET_KEY=<openssl rand -hex 32>
CORS_ORIGINS=https://your-domain.com
BACKEND_IMAGE=ghcr.io/YOUR_ORG/YOUR_REPO/backend:latest
HTTP_PORT=80
```

### 3. First manual start

```bash
echo "$GHCR_TOKEN" | docker login ghcr.io -u YOUR_GITHUB_USER --password-stdin
docker compose -f docker-compose.prod.yml up -d
curl -s http://localhost/health
```

### 4. TLS (optional)

Use **Certbot** on the host with nginx, or terminate TLS at a cloud load balancer. For host-level HTTPS:

```bash
sudo apt install certbot python3-certbot-nginx
# Point DNS to VPS, then obtain certificate for your domain
```

Update `deploy/nginx.conf` with `listen 443 ssl` and certificate paths after certbot, or proxy from host nginx to the compose nginx container.

## What deploys automatically on push to `main`

| Artifact | Destination |
|----------|-------------|
| Backend Docker image | GitHub Container Registry (`ghcr.io/.../backend:latest` + SHA tag) |
| Android APK | GitHub Actions artifact (download from workflow run) |
| Running containers on VPS | Only if `ENABLE_VPS_DEPLOY=true` and production secrets are configured |

## Mobile app (Flutter)

| Item | Location / notes |
|------|------------------|
| App source | `auto_diag/` |
| API base URL | Set in app config / build flavors for production (not committed) |
| FCM | Firebase project → `google-services.json` (Android), keys in Firebase console |
| CI | `flutter test` + `flutter analyze` on every PR |

Download release APK from the **Deploy** workflow run → Artifacts → `autodiag-android-apk`.

## Rollback

### Backend on VPS

```bash
cd /opt/autodiag
export BACKEND_IMAGE=ghcr.io/OWNER/REPO/backend:<previous-sha-or-tag>
docker compose -f docker-compose.prod.yml pull backend
docker compose -f docker-compose.prod.yml up -d backend
```

### Database

Take volume snapshots before major releases (`pgdata` volume). Restore from backup if migration fails.

### Mobile

Redistribute a previous APK from an older workflow artifact or Play Store internal track.

## Local development

```bash
# Database + API
docker compose up -d

# Flutter
cd auto_diag && flutter pub get && flutter run
```

## Manual VPS connection (when CD is disabled)

Until `ENABLE_VPS_DEPLOY` is enabled:

1. Push to `main` and wait for GHCR image build.
2. SSH to VPS, `docker compose pull` / `up` as in section 3.

## Security checklist

- Never commit `.env`, SSH keys, or Firebase `google-services.json` with secrets
- Rotate `SECRET_KEY` and DB passwords for production
- Restrict GHCR package visibility or use deploy PAT with minimal scope
- Use `production` environment protection on GitHub
