# <Product name>

<One sentence: who books what with whom.>

## Run locally

```bash
pnpm install
docker compose -f infra/docker-compose.yml up -d
pnpm db:migrate && pnpm db:seed
pnpm dev
```

## Map

| Folder | What it is |
|---|---|
| `apps/web` | Host dashboard and the public booking pages |
| `apps/api` | REST API: event types, availability, slots, bookings, calendars |
| `apps/worker` | Reminders, emails, calendar writes, sync |
| `packages/shared` | Contracts and time helpers shared by web and api |
| `packages/db` | Migrations and seed |
| `specs/` | What we build and why |

Each folder has its own README. Read it before changing that folder.

## Rules

- Instants in UTC; rules in local time with an IANA zone.
- Slots come from the server. The database blocks double booking.
- Emails, reminders and calendar writes are jobs.
- Pages compose components. Every screen has loading, empty, error and content states.
