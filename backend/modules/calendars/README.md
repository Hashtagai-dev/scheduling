# calendars module

**Owns:** `calendar_connections`, `calendars`, `busy_times_cache`, `booking_references` (calendar kind). See `decisions/003-calendar-sync.md`.

- **OAuth:** state + PKCE, minimal scopes, refresh token encrypted. List the calendars after connecting and pick sensible defaults (primary = conflicts + destination).
- `busyTimes(userId, range)`: for each conflict calendar, use the cache when it is fresh, else query the provider and store start/end only.
- **Writes:** `createEvent`, `updateEvent`, `deleteEvent` in the destination calendar, called from jobs with retries.
- **Push channels:** create on connect, renew daily for those expiring within 48 h, and invalidate the cache on notification.
