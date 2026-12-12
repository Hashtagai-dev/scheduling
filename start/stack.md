# Stack: what can be used, and when

## Default: Angular + NestJS

| Part | Choice | Notes |
|---|---|---|
| Web | **Angular 20+**: standalone, zoneless, signals | SSR for the public booking pages (fast first paint, link previews) |
| API | **NestJS** | |
| DB | **PostgreSQL 16** + Prisma / Drizzle / Kysely | `btree_gist` exclusion constraint for double booking |
| Time | **Temporal** (`@js-temporal/polyfill` until native) or **Luxon** | Never `Date` arithmetic for local times. Never Moment |
| Jobs | **pg-boss** with scheduled jobs (`startAfter`) | Reminders at exact times |
| Calendars | `googleapis` (Calendar v3), `@microsoft/microsoft-graph-client`, CalDAV (`tsdav`) for iCloud | |
| Video | Google Meet (via the event's `conferenceData`), Zoom API, Teams (Graph), or Daily / Jitsi | |
| Email | Resend / Postmark + `.ics` via `ical-generator` | |
| SMS | Twilio | |
| Payments | Stripe Checkout | |

## Track B: Next.js

Next.js 15+ App Router (what Cal.com uses), Drizzle or Prisma, Inngest / Trigger.dev for
scheduled reminders. The public pages are server-rendered.

## Other languages

| Language | Framework | Time zones | Jobs |
|---|---|---|---|
| Python | Django / FastAPI | `zoneinfo` (stdlib) | Celery beat / Procrastinate |
| Ruby | Rails 8 | `ActiveSupport::TimeZone` | Solid Queue |
| PHP | Laravel | Carbon | Horizon |
| Go | chi + sqlc | `time.LoadLocation` | River |

## Not recommended

| Option | Why |
|---|---|
| Computing slots in the browser | Leaks busy times, and the guest's clock and zone data may be wrong |
| Storing "09:00" as a UTC timestamp for weekly availability | Daylight saving shifts it by an hour twice a year |
| Fixed offsets (`+01:00`) instead of IANA zones | Wrong half of the year |
| Calling Google for every slot page view without cache | Rate limits and slow pages |
| Cron that scans all bookings every minute for reminders | Use scheduled jobs per reminder |
