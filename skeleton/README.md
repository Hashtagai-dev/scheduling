# skeleton/

The folder tree of the **project you will create**, with the README of each folder at the same
path (`skeleton/apps/api/README.md` → `apps/api/README.md`). `PROJECT_README.md` becomes the
root `README.md`. Skill: `folder-readmes`.

The default stack is shown. For other stacks, keep the same folders and rules
(`start/stack.md` maps them).

```
<project>/
├── README.md                    ← PROJECT_README.md
├── apps/
│   ├── web/                     Angular 20+ (SSR for public booking pages)
│   │   └── src/app/
│   │       ├── core/  layout/  shared/ui/
│   │       └── features/        auth, event-types, availability, bookings, calendars, booking-page, team, settings
│   ├── api/                     NestJS
│   └── worker/                  pg-boss jobs (reminders, calendar sync, emails)
├── packages/
│   ├── shared/                  contracts, slot types, time helpers (Temporal / Luxon)
│   └── db/
├── e2e/
├── infra/
└── specs/
```
