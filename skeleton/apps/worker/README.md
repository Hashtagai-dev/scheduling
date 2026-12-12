# apps/worker

The background job process (pg-boss by default). Same modules as the API, separate entrypoint.

**Jobs** (`src/jobs/`):
- `bookings.confirmed (emails + calendar write + webhooks)`
- `reminders.send (scheduled per booking)`
- `calendars.refresh-busy (push notifications or polling)`
- `calendars.renew-watch (Google channels expire)`
- `bookings.expire-unpaid`
- `mail.send, sms.send`

**Rules** (`guides/async-work.md`):
- Jobs are idempotent and receive ids, not whole objects.
- Retries with backoff, then a dead-letter state.
- No personal data in payloads or logs.
