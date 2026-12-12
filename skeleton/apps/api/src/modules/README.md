# modules/

`users`, `event-types`, `availability`, `slots`, `bookings`, `calendars`, `conferencing`,
`notifications`, `teams`, `payments`, `webhooks`. Each one is described in the Blueprint's
`backend/modules/<name>/README.md`.

**Rules:**
- Time logic uses the shared helpers (Temporal). No `new Date(localString)`.
- Bookings are created only through `bookings.create`. It is the one path that handles the
  constraint and its side effects.
