# backend/

**Read when:** building the API or the worker.

The default is NestJS + PostgreSQL + pg-boss: a modular monolith with `apps/api` and
`apps/worker`.

```
apps/api/src/modules/
├── users/            profile, username, time zone
├── event-types/      CRUD, questions, locations
├── availability/     schedules, rules, overrides + slot computation
├── bookings/         create (exclusion constraint), cancel, reschedule, confirm, manage tokens
├── calendars/        OAuth connections, busy times cache, write events, push channels
├── conferencing/     Google Meet / Zoom / Teams / Daily links
├── notifications/    emails with .ics, reminders (scheduled jobs), SMS
├── teams/            members, round-robin selection, collective
├── payments/         Stripe Checkout for paid events, holds
└── webhooks/         outgoing booking events
```

## Examples (the hard parts)

| File | Shows |
|---|---|
| `modules/availability/examples/compute-slots.ts` | Rules in a zone → UTC intervals → minus busy → slots, safe across daylight saving |
| `modules/bookings/examples/create-booking.ts` | Validate, insert under the exclusion constraint, map `23P01`, enqueue side effects |
| `modules/notifications/examples/booking-ics.ts` | A correct `.ics` for request, update and cancel |
