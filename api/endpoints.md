# Endpoints

**Auth:**
- **host**: signed in, owns the resource (or is a team admin);
- **public**: no account;
- **token**: an attendee token from the email link.

## Public (booking pages)

| Method & path | Who | Notes |
|---|---|---|
| `GET /public/:username` | public | Host profile + visible event types |
| `GET /public/:username/:slug` | public | Event type for the page (no private fields) |
| `GET /slots?eventTypeId=&from=&to=&length=&timeZone=` | public | `{ slots: { "2026-03-10": ["2026-03-10T09:00:00Z", …] } }`, grouped by the **guest's** local date. Max range 35 days. Cached 30 s per event type and range |
| `POST /bookings` | public | `{ eventTypeId, start, length?, attendee: { name, email, timeZone, phone? }, answers, rescheduleUid?, rescheduleToken? }` → `201 { uid, status, start, end, location, manageToken }`. `Idempotency-Key` required. Errors: `SLOT_TAKEN`, `SLOT_NOT_AVAILABLE`, `OUTSIDE_BOOKING_WINDOW`, `DAILY_LIMIT_REACHED` |
| `GET /bookings/:uid?token=` | token | Confirmation / manage page data |
| `POST /bookings/:uid/cancel` | token | `{ reason? }`. Refused after the cancellation deadline (`CANCELLATION_CLOSED`) |
| `POST /bookings/:uid/reschedule` | token | `{ start }`. The new booking points to the old one (`rescheduled_from`); the old one is cancelled in the same transaction |

## Host

| Method & path | Notes |
|---|---|
| `GET/POST /event-types` · `GET/PATCH/DELETE /event-types/:id` | Slug unique per owner. `POST …/duplicate` |
| `GET/POST /schedules` · `GET/PATCH/DELETE /schedules/:id` | `PATCH` replaces the rules and overrides as a whole: `{ name, timeZone, rules: [{ day, start, end }], overrides: [{ date, start?, end? }] }` |
| `GET /bookings?status=upcoming\|pending\|past\|cancelled&cursor=` | |
| `POST /bookings/:uid/confirm` · `POST /bookings/:uid/reject` | Pending only |
| `POST /bookings/:uid/cancel-by-host` · `POST /bookings/:uid/no-show` | |
| `GET /calendars` · `GET /calendars/connect/:provider` (OAuth) · `PATCH /calendars/:id` · `DELETE /calendar-connections/:id` | |
| `POST /calendars/google/notify` · `POST /calendars/microsoft/notify` | Provider push, validated |
| `GET/POST/DELETE /webhooks` | Events: `booking.created`, `booking.cancelled`, `booking.rescheduled`, `booking.confirmed` |

## Error codes the UI must handle

`SLOT_TAKEN`, `SLOT_NOT_AVAILABLE`, `OUTSIDE_BOOKING_WINDOW`, `DAILY_LIMIT_REACHED`,
`CANCELLATION_CLOSED`, `INVALID_TIME_ZONE`, `CALENDAR_NEEDS_RECONNECT`, `SEATS_FULL`,
`PAYMENT_REQUIRED`.
