# Backend conventions

**Read when:** creating the API, a module, an endpoint, a migration, configuration or logging.

## Shape: modular monolith first

Start as **one deployable service with strong internal modules**. This is what Shopify, GitHub and
Basecamp run at scale. Split a module into its own service only when one of these is measured to
be true:
- it needs a different scaling profile, such as a video transcoder or an AI worker;
- a separate team owns it;
- it has a different security boundary.

Microservices on day one multiply infrastructure and failure modes without benefit.

```
api/            HTTP entrypoint (controllers, middleware)
worker/         background jobs entrypoint (same codebase, separate process)
modules/        one folder per business capability (users, billing, bookings…)
shared/         cross-cutting: db, auth, config, logging, errors, pagination
```

- Modules talk through their **public service API** or **domain events**. They never touch another
  module's tables directly.
- Each module owns its tables.

## Framework defaults by language

| Language | Default | Alternatives | ORM / data | Validation |
|---|---|---|---|---|
| TypeScript | **NestJS** (structure, DI, large teams) | Fastify, Hono (lean or edge), Next.js route handlers (small, same repo as UI) | **Prisma** or **Drizzle**; Kysely for SQL-first | Zod, or class-validator in Nest |
| Python | **FastAPI** (APIs) | Django + DRF (admin-heavy, batteries included) | SQLAlchemy 2 + Alembic; Django ORM | Pydantic v2 |
| Go | **net/http + chi** or Echo | Gin | **sqlc** + pgx; GORM only if needed | go-playground/validator |
| Ruby | **Rails 8** | — | Active Record | model validations |
| PHP | **Laravel 11+** | Symfony | Eloquent | Form Requests |
| Java / Kotlin | **Spring Boot 3** | Ktor, Quarkus | JPA/Hibernate, jOOQ | Bean Validation |
| C# | **ASP.NET Core** (minimal APIs or controllers) | — | EF Core | FluentValidation |
| Elixir | **Phoenix** | — | Ecto | Ecto changesets |

The database is **PostgreSQL** unless the Blueprint says otherwise:
- **SQLite / libSQL:** for single-server or local-first apps.
- **MySQL:** only when the host requires it.
- **MongoDB:** only for genuinely document-shaped data with no cross-document transactions.

## API design

- REST with plural nouns: `GET /projects`, `POST /projects`, `GET /projects/{id}`,
  `PATCH /projects/{id}`, `DELETE /projects/{id}`.
- Actions that are not CRUD use sub-resources: `POST /invoices/{id}/send`.
- **Version the API** in the path (`/v1`) once there are external clients.
- **JSON in camelCase** (or the ecosystem norm, but consistent). Dates in ISO-8601 UTC. Money as
  `{ amount: 1999, currency: "EUR" }`.
- **Errors as RFC 9457 Problem Details:**
  `{ type, title, status, detail, instance, code, errors[] }`. `code` is stable and
  machine-readable (`SLOT_TAKEN`). `errors[]` lists field validation messages.
- **Status codes:**

  | Code | When |
  |---|---|
  | 200 / 201 / 204 | success |
  | 400 | malformed request |
  | 401 | not signed in |
  | 403 | signed in, not allowed (use 404 when existence itself is private) |
  | 404 | not found |
  | 409 | conflict / duplicate |
  | 422 | validation failed |
  | 429 | rate limited |
  | 5xx | the server's fault, never the client's |

- **Idempotency:** `POST` endpoints that create money movements, bookings or messages accept an
  `Idempotency-Key` header. Store the key with its response for 24 h.
- **Pagination:** cursor or offset as in `guides/data-fetching.md`. Return
  `{ items, nextCursor }` or `{ items, page, pageSize, total }`.
- **Contracts:**
  - Generate an **OpenAPI** document from the code: Nest Swagger, FastAPI, zod-openapi.
  - Generate client types from it, or share a Zod/TypeScript package in a monorepo.
  - Never hand-maintain two copies of the same type.
- **GraphQL** only when many clients need very different shapes of a large graph. **tRPC** only
  when the client and server are both TypeScript in one repo and the API is private.

## Data and migrations

- Every change goes through a **migration file** in version control: Prisma migrate, Drizzle kit,
  Alembic, Rails or Laravel migrations, goose or atlas.
- Never edit a migration that has already run in production.
- **Zero-downtime changes** follow expand → migrate → contract:
  1. Add the nullable column.
  2. Backfill it in batches.
  3. Switch the code.
  4. Add the constraint.
  5. Drop the old column in a later release.
- Constraints live in the database: `NOT NULL`, `UNIQUE`, `CHECK`, foreign keys with an explicit
  `ON DELETE`. The app validates too, but the DB is the last line.
- Add `created_at` and `updated_at` (`timestamptz`) everywhere. Add `deleted_at` (soft delete)
  only where users can restore things, or where an audit trail requires it.
- **Transactions** wrap every use case that writes more than one row. Keep them short and never
  hold one open across an external call.
- **Multi-tenant data:**
  - A `tenant_id` / `organization_id` on every tenant-owned table, indexed.
  - Every query is filtered by it, enforced in one place (repository base or middleware).
  - PostgreSQL Row-Level Security as defence in depth.

## Configuration

- Read **environment variables once at startup** and validate them: Zod, Pydantic Settings,
  envconfig. Crash on start if one is missing.
- Commit a `.env.example` with every key and no real values. Never commit `.env`.
- Secrets in production come from the platform's secret store. They never appear in images, logs
  or the frontend.

## Logging and observability

- **Structured JSON logs:** pino, structlog, slog, Lograge. Include `requestId`, `userId` (an id,
  not an email), `tenantId`, route and duration.
- **Never log** passwords, tokens, full card numbers, request bodies of auth or payment endpoints,
  or personal data beyond ids.
- Return a **request id** header and propagate it to jobs.
- **Health endpoints:**
  - `/health/live`: the process is up.
  - `/health/ready`: the DB and dependencies are reachable.
- **OpenTelemetry** traces and metrics once there is more than one process. Error tracking with
  Sentry or the like.

## Security baseline

See `guides/security.md`. On every endpoint:
- authentication;
- authorization (by role and by ownership or tenant);
- input validation;
- rate limits on auth and expensive endpoints.
