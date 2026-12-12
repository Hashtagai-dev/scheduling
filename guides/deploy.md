# Environments, CI and deploy

**Read when:** setting up the repository, CI, Docker, hosting or the first deploy.

## Environments

| Environment | Purpose | Data |
|---|---|---|
| local | Development on a laptop | Seeded fake data (`pnpm db:seed`). Services in Docker Compose: Postgres, Redis, Mailpit, MinIO |
| preview | One per pull request (Vercel, Netlify, Railway, Render, Fly) | Fake or anonymized |
| staging | Optional; mirrors production for risky releases | Anonymized |
| production | Real users | Real data, backed up |

- Keep the same code and the same image in every environment. Only configuration changes.
- **Local email goes to Mailpit, payments to the provider's test mode, files to MinIO.** Never
  send real emails or SMS from local or preview.

## Repository layout

- **One app, one repo:** the standard layout of the framework.
- **Frontend + backend + worker + shared types:** use a **pnpm workspace** monorepo, with
  **Turborepo** or **Nx** for cached builds and affected-only CI.

  ```
  apps/web  apps/api  apps/worker  packages/shared  packages/ui  packages/db
  ```

- Each app has its own `Dockerfile` (multi-stage, non-root user, `node:22-alpine` or distroless).

## CI pipeline (GitHub Actions or equivalent)

On every pull request:
1. Install with the lockfile (`pnpm install --frozen-lockfile`) and restore the cache.
2. Run lint, then type-check, then unit and integration tests (Postgres as a service container),
   then build.
3. Run E2E on the critical journeys (Playwright) against the built app.
4. Run a secret scan and a dependency audit.

On `main`:
1. Build the images, tagged `:<git-sha>`.
2. Run the migrations as a separate step, before the new version takes traffic.
3. Deploy. Check `/health/ready`. Roll back automatically if it fails.

## Hosting: choose by the questionnaire answers

| Situation | Good default |
|---|---|
| Next.js / SvelteKit / Nuxt frontend, small team | Vercel or Netlify (frontend), plus a managed Postgres (Neon, Supabase) |
| Full-stack app with a worker, low ops | Railway, Render or Fly.io: web, worker and Postgres in one place |
| Cost control, own server | A VPS (Hetzner, DigitalOcean) with Docker plus Coolify, Dokploy or Kamal |
| Enterprise, compliance, scale | AWS / GCP / Azure: containers (ECS / Cloud Run / AKS), managed DB, IaC with Terraform or Pulumi |
| Static site / docs | Cloudflare Pages, Netlify, GitHub Pages |

## Production must-haves

- **Domain and TLS:**
  - HTTPS redirect.
  - Frontend and API on the same site (`app.x.com` + `api.x.com`, or `/api`) for simple cookies.
- **Database:**
  - Automated daily backups plus point-in-time recovery.
  - One restore drill before launch.
  - A connection pooler (PgBouncer or the platform's) for serverless or many workers.
- **Object storage** for user files (S3, R2, GCS), private by default, served through signed URLs
  or a CDN.
- **Email:**
  - A transactional provider: Resend, Postmark, SES.
  - SPF, DKIM and DMARC set on the domain.
- **Monitoring:**
  - Error tracking (Sentry).
  - Uptime checks.
  - Logs kept ≥ 14 days.
  - Alerts on error rate, queue failures and DB CPU and storage.
- **Scaling:**
  - Web stays stateless: sessions in the DB or Redis, files in object storage. Scale it
    horizontally.
  - Workers scale on queue depth.
