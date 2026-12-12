# 002: The database prevents double booking

**Status:** accepted

**Constraint:**

```sql
EXCLUDE USING gist (host_id WITH =, tstzrange(blocked_start, blocked_end, '[)') WITH &&)
WHERE (status IN ('pending', 'confirmed'))
```

- `blocked_start` / `blocked_end` include the buffers, so buffers are enforced as well.
- Cancelled and rejected bookings do not block.
- A concurrent insert fails with `23P01` (exclusion violation). The API maps it to `409
  SLOT_TAKEN`, and the UI refreshes the slots: "This time was just taken. Choose another one".
- **Team round-robin:**
  1. Pick a host who is free (least recently booked, or by weight).
  2. Insert.
  3. On `23P01`, try the next free host, up to 3 tries.
- **Seats (Q10):**
  - Seated events use **one booking per slot** (the "occurrence") with many attendees.
  - The attendee insert locks the booking row and checks `count < seats`.
  - The exclusion constraint still blocks other event types in that time.
- **Pending (requires confirmation)** also blocks, so the host is not double-booked while
  deciding. **Unpaid bookings** block for 15 minutes, then a job cancels them
  (`bookings.expire-unpaid`).
- **External calendar conflicts** cannot be enforced by the database. They are checked when
  computing slots (with the cache) and again right before insert, with a fresh query when the
  cache is older than 1 minute.
