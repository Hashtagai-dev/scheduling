# Blueprint: scheduling

An appointment booking product. Hosts define **event types** ("30-min intro call") and their
**availability**. Guests open a public link, pick a free slot **in their own time zone** and
book. It includes:
- connected Google / Outlook calendars, so busy times are respected and bookings are added;
- video links (Google Meet, Zoom, Teams, or your own);
- email and SMS reminders;
- reschedule and cancel links;
- buffers, minimum notice and daily limits;
- paid bookings (optional);
- team scheduling (round-robin or everyone together).

Fits Calendly / Cal.com-style products, clinics, salons, consultants and support desks.

> **You are the agent.** Read `start/how-to-work.md` once. It says how to read this Blueprint
> without wasting tokens, what you may decide alone and how to verify.

## Start here

| The request is… | Read, in this order |
|---|---|
| **A new booking app** | `start/questionnaire.md` (ask) → `start/spec-driven.md` → `start/stack.md` → `architecture/` → `skeleton/README.md` → `data/` → `api/` → `backend/` → `frontend/` |
| Time zones, daylight saving, "slots are wrong by an hour" | `architecture/decisions/001-time.md` → `backend/modules/availability/examples/compute-slots.ts` |
| Two people booked the same time | `architecture/decisions/002-no-double-booking.md` → `backend/modules/bookings/examples/create-booking.ts` |
| Google / Outlook calendars | `architecture/decisions/003-calendar-sync.md` → `backend/modules/calendars/` |
| Reminders, emails, SMS | `backend/modules/notifications/` → `guides/async-work.md` |
| Teams, round-robin | `backend/modules/teams/` |
| Taking payment for a booking | `backend/modules/payments/` |
| A new booking rule (limits, buffers…) | skill `add-booking-rule` |
| Any screen | `frontend/pages.md` → `guides/ui-states.md` |

Always read `architecture/overview.md` and `architecture/anti-patterns.md` first.

## Map

```
scheduling/
├── start/          how to work · questionnaire · stack choices · spec-driven process
├── architecture/   overview · anti-patterns · security · references · decisions/
├── data/           data model + PostgreSQL schema
├── api/            endpoints
├── backend/        module structure · one README per module · examples of the hard parts
├── frontend/       screens with their components and states · design
├── infra/          processes, environments, deploy
├── skeleton/       the folder tree of the project you will create, with a README per folder
├── guides/         shared engineering guides (UI states, queues, data fetching, components…)
├── skills/         tasks the agent can run (installed into .claude/skills)
└── workflows/      new project · launch checklist
```

## Non-negotiable rules

1. **Store instants in UTC (`timestamptz`) and rules in local time with an IANA zone** (`Europe/Lisbon`). Never store offsets like `+01:00` as a zone.
2. **Slots are computed on the server** from availability − busy times − buffers − limits, in the host's zone, then shown in the guest's zone.
3. **The database prevents double booking** with an exclusion constraint on the host's time range. The slot check before insert is only for a good message.
4. **External calendars are read for busy times and written for new bookings**, never trusted as the only record. The booking row is the source of truth.
5. **Reminders, emails and calendar writes are jobs**, never inside the booking request.
6. **Public booking pages show no private data:** only free slots, never the titles of busy events.
7. **Every screen has loading, empty, error and content states** (`guides/ui-states.md`).
8. **Componentize every screen and write human-readable code** (`guides/components.md`):
   - a page composes;
   - repeated items and named UI concepts are components;
   - full names, small functions, no clever one-liners.
9. **If no stack is requested**, use the defaults in `start/stack.md`.
