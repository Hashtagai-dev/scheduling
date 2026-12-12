# features/

| Folder | Routes | Owns |
|---|---|---|
| `auth/` | `/login`, `/signup` | Auth |
| `onboarding/` | `/onboarding` | Username, time zone, connect calendar, first availability |
| `event-types/` | `/event-types`, `/event-types/:id` | Event type list and editor |
| `availability/` | `/availability`, `/availability/:id` | Weekly schedules and date overrides |
| `bookings/` | `/bookings/:tab` | Upcoming, unconfirmed, past, cancelled |
| `calendars/` | `/settings/calendars` | Connected calendars and conflict checking |
| `booking-page/` | `/:user`, `/:user/:eventSlug`, `/booking/:uid` | Public pages: profile, slot picker, form, confirmation, reschedule, cancel |
| `team/` | `/teams/:slug/*` | Team members and team event types |
| `settings/` | `/settings/*` | Profile, branding, notifications, webhooks |

Each feature has:
- `<feature>.routes.ts`;
- `pages/` (routed screens: data + four states);
- `components/` (presentational);
- `<feature>.service.ts`.

A feature never imports another feature.
