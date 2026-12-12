# Anti-patterns

| Don't | Why it breaks | Do instead |
|---|---|---|
| `new Date('2026-03-29T09:00')` for a host rule | Uses the server's zone; wrong around daylight saving | `Temporal.ZonedDateTime.from({ …, timeZone: host.timeZone })` |
| Weekly hours stored as UTC times | 09:00 Lisbon is 08:00 UTC in summer, 09:00 in winter | Store `09:00` + `Europe/Lisbon`; convert per date |
| Offsets as zones (`GMT+1`) | Ignores daylight saving | IANA names only; validate with `Intl.supportedValuesOf('timeZone')` |
| Check "is the slot free?" then insert | Two requests pass the check | The exclusion constraint decides; catch `23P01` → `SLOT_TAKEN` |
| Calling Google Calendar inside `POST /bookings` | Slow; Google errors fail bookings | Insert, return, then a job writes the event (with retries) |
| Showing busy event titles on the public page | Privacy leak | Free slots only |
| Trusting the guest's clock or zone for validation | Wrong or manipulated | The server validates against `now()` and the host rules |
| One cron scanning all bookings for reminders | Load, missed or duplicate reminders | A scheduled job per reminder, keyed by `booking_id + kind`; cancelled when the booking changes |
| Cancel links with the booking id | Guessable | Random token (hashed in the DB), per attendee |
| Deleting cancelled bookings | Lost history, broken analytics | `status = cancelled` + `cancelled_at` + reason; frees the slot because the constraint ignores cancelled |
| Building a full calendar UI before the slot picker works | Time spent on the wrong part | The slot picker and booking flow first |
| One huge booking-page component | Hard to change | `BookingPage` composes `HostCard`, `EventSummary`, `MonthCalendar`, `SlotList`, `TimeZoneSelect`, `BookingForm` |
