# infra/

- `docker-compose.yml`: local services.
- A Dockerfile per app (multi-stage, non-root).
- `.env.example` with every key and no values.

**Rule:** no secrets in this folder.
