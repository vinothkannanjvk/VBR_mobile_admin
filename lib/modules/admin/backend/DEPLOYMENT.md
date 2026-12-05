# VBR Backend Deployment Guide

This guide provides everything required to deploy the **VBR** (`VBR - 3D & 4D Prediction Analyst`) NestJS + PostgreSQL backend service to our shared Azure gateway.

---

## 1. Create Dedicated Azure PostgreSQL Database (`VBR_db`)

Create a logical PostgreSQL database named `VBR_db` on your Azure Database for PostgreSQL Flexible Server before deploying the container:

```bash
psql "host=<AZURE_PG_HOST> port=5432 dbname=postgres user=<PG_ADMIN_USER> sslmode=require" \
  -c 'CREATE DATABASE "VBR_db";'
```

Your resulting `DATABASE_URL` will look like:

```text
postgresql://<PG_ADMIN_USER>:<PG_PASSWORD>@<AZURE_PG_HOST>:5432/VBR_db?schema=public&sslmode=require
```

---

## 2. Required Environment Variables / Azure App Settings

Configure these App Settings on your Azure Container App / Web App for Containers (never commit real secrets to git):

| Variable | Required Value / Format | Notes |
| --- | --- | --- |
| `NODE_ENV` | `production` | Enables production runtime |
| `PORT` | `4000` | Container listen port |
| `WEBSITES_PORT` | `4000` | Azure App Service container port binding |
| `API_PREFIX` | `api/v1` | Internal NestJS prefix (do not include `/vbr`) |
| `APP_NAME` | `VBR` | Application slug |
| `APP_DISPLAY_NAME` | `VBR` | Swagger & health metadata title |
| `DATABASE_URL` | `postgresql://...` | Connection string targeting `VBR_db` |
| `JWT_ACCESS_SECRET` | `<32+ char random secret>` | Access token signing secret |
| `JWT_ACCESS_EXPIRES_IN` | `15m` | Access token TTL |
| `JWT_REFRESH_SECRET` | `<32+ char random secret>` | Refresh token signing secret |
| `JWT_REFRESH_EXPIRES_IN` | `7d` | Refresh token TTL |
| `CORS_ORIGINS` | `https://app-service-api-c3hwa9dpeggseyb5.centralindia-01.azurewebsites.net,https://vbr-admin.gentlerock-8d88694a.centralindia.azurecontainerapps.io` | Comma-separated allowed origins |
| `SWAGGER_PRODUCTION_SERVER_URL` | `https://app-service-api-c3hwa9dpeggseyb5.centralindia-01.azurewebsites.net/vbr` | Production Swagger server base URL |
| `SWAGGER_DIRECT_SERVER_URL` | `https://vbr-api.gentlerock-8d88694a.centralindia.azurecontainerapps.io` | Direct Container App URL |
| `AZURE_BLOB_STORAGE_CONNECTION_STRING` | `<optional Azure Storage conn string>` | For proof & follow image uploads (falls back to `./uploads`) |
| `AZURE_BLOB_CONTAINER_NAME` | `vbr-uploads` | Blob container name |

---

## 3. Build & Push the Docker Image

From the `backend` directory (`lib/modules/admin/backend`):

```bash
# Build image locally
docker build -t vbr-api:latest .

# Tag & push to GHCR
docker tag vbr-api:latest ghcr.io/<ORG_OR_USER>/vbr-api:latest
docker push ghcr.io/<ORG_OR_USER>/vbr-api:latest

# Or tag & push to ACR
az acr login --name <ACR_NAME>
docker tag vbr-api:latest <ACR_NAME>.azurecr.io/vbr-api:latest
docker push <ACR_NAME>.azurecr.io/vbr-api:latest
```

The container entrypoint automatically runs `npx prisma migrate deploy && node dist/main` on boot.

---

## 4. Shared Azure Gateway Reverse-Proxy Routing Rule

Mount the reverse-proxy / path-routing rule on `https://app-service-api-c3hwa9dpeggseyb5.centralindia-01.azurewebsites.net`:

- Match path: `/vbr/*`
- Strip the `/vbr` prefix
- Forward to the `vbr-api` container on port `4000` (`/*`)

Example Nginx / YARP / Envoy location snippet:

```nginx
location /vbr/ {
    rewrite ^/vbr/(.*)$ /$1 break;
    proxy_pass http://vbr-api:4000;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
}
```

Resulting live URLs:
- **API Base**: `https://app-service-api-c3hwa9dpeggseyb5.centralindia-01.azurewebsites.net/vbr/api/v1`
- **Swagger UI**: `https://app-service-api-c3hwa9dpeggseyb5.centralindia-01.azurewebsites.net/vbr/api/docs`
- **Liveness Health**: `https://app-service-api-c3hwa9dpeggseyb5.centralindia-01.azurewebsites.net/vbr/health`
- **DB Readiness Health**: `https://app-service-api-c3hwa9dpeggseyb5.centralindia-01.azurewebsites.net/vbr/health/db`
- **Admin Panel**: `https://vbr-admin.gentlerock-8d88694a.centralindia.azurecontainerapps.io`

---

## 5. Seed Database Once & Verify Deployment

Run the idempotent seed script once against `VBR_db` (from inside the running container or CI/CD):

```bash
npx prisma db seed
```

Verify live endpoints with `curl`:

```bash
# Liveness
curl -i https://app-service-api-c3hwa9dpeggseyb5.centralindia-01.azurewebsites.net/vbr/health

# Database readiness
curl -i https://app-service-api-c3hwa9dpeggseyb5.centralindia-01.azurewebsites.net/vbr/health/db

# Public app config & content
curl -s https://app-service-api-c3hwa9dpeggseyb5.centralindia-01.azurewebsites.net/vbr/api/v1/app/config
curl -s https://app-service-api-c3hwa9dpeggseyb5.centralindia-01.azurewebsites.net/vbr/api/v1/content/about_us

# Admin login smoke check
curl -X POST https://app-service-api-c3hwa9dpeggseyb5.centralindia-01.azurewebsites.net/vbr/api/v1/admin/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@vbr.com","password":"admin123"}'
```

---

## 6. Demo Login Credentials (QA / Staging)

> **Security Note:** Rotate all seeded passwords immediately before exposing production to end users, or override `SEED_ADMIN_PASSWORD` and `SEED_USER_PASSWORD` prior to seeding.

| Account Type | Role | Identifier / Email | Password | Login Endpoint |
| --- | --- | --- | --- | --- |
| Super Admin | `SUPER_ADMIN` | `admin@vbr.com` | `admin123` | `POST /api/v1/admin/auth/login` |
| Content Admin | `CONTENT_ADMIN` | `content@vbr.com` | `admin123` | `POST /api/v1/admin/auth/login` |
| Notification Admin | `NOTIFICATION_ADMIN` | `notify@vbr.com` | `admin123` | `POST /api/v1/admin/auth/login` |
| Mobile VIP User | `USER` (`isVip: true`) | `vip@vbranalyst.com` / `+91 98765 42120` | `password123` | `POST /api/v1/auth/login` |
| Mobile User | `USER` (`isVip: false`) | `ahmad.razak@gmail.com` / `+60 17-890 1234` | `password123` | `POST /api/v1/auth/login` |
