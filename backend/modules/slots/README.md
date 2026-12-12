# slots module

**Owns:** `GET /slots` and `freeHostFor()`.

- Loads the inputs for `availability.computeSlots`:
  - the schedule;
  - bookings in range (`pending` + `confirmed`);
  - external busy times;
  - the daily counts for `max_per_day`.
- **Groups the result by the guest's local date** for the calendar UI.
- **Caches** the response for 30 s per (event type, range, length). Any booking for that host invalidates it.
- `freeHostFor(eventType, start, length)` re-checks one slot right before booking. It returns the chosen host (round-robin), or `undefined`.
