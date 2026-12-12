# Overview

```
 guest ──► public booking page (SSR) ──► GET /slots ──► slots service
                                                  ├─ availability rules (host zone)
                                                  ├─ existing bookings (DB)
                                                  └─ busy times cache ◄── calendars (Google / Microsoft / CalDAV)
          POST /bookings ──► transaction: insert booking (exclusion constraint) ──► jobs
                                                         worker: emails + .ics, calendar write + video link,
                                                                 reminders scheduled, webhooks
```

## Concepts

| Concept | Meaning |
|---|---|
| **Event type** | What can be booked: title, slug, length(s), location, rules, questions, host(s) |
| **Schedule** | A named weekly availability ("Working hours") in an IANA zone, plus date overrides |
| **Slot** | A possible start time: `[start, start + length)` that fits all rules |
| **Booking** | A reserved time with attendees. Status `pending`, `confirmed`, `cancelled`, `rejected` |
| **Busy time** | A period the host is not free: other bookings + external calendar events |
| **Buffer** | Free time required before and after (not shown to the guest) |

## Slot computation (`backend/modules/availability/examples/compute-slots.ts`)

1. **Range:** the guest asks for a date range (one month view). Clamp it:
   - start at `now + minimumNotice`;
   - end at `now + bookingWindow` (e.g. 60 days).
2. **Availability:**
   - For each day in the host zone, take the override for that date if there is one, else the
     weekday rules.
   - Turn the local times into UTC instants **with the zone rules of that date** (this handles
     daylight saving).
3. **Subtract busy times:**
   - bookings of the host, each widened by the event's buffers;
   - external busy times.
4. **Cut into slots:** every `slotInterval` (default = length) from the start of each free
   interval. Keep the slots where `[start − bufferBefore, start + length + bufferAfter)` fits.
5. **Limits:** drop days that reached the daily or weekly maximum of bookings.
6. **Teams:**
   - **collective:** the intersection of all hosts;
   - **round-robin:** the union, remembering which hosts are free per slot.
7. Return UTC instants. **The browser formats them in the guest's zone.**

## Booking flow

1. `POST /bookings { eventTypeId, start, attendee, answers, timeZone }`.
2. The server recomputes that this one slot is valid, for a clear error.
3. It inserts the booking with `status = confirmed` (or `pending`). The exclusion constraint
   rejects overlaps (`decisions/002`).
4. In the same transaction it inserts the attendee, the `cancel_token` (hashed) and enqueues
   `bookings.confirmed`.
5. **Worker:**
   - create the calendar event (with the video link) in the host's destination calendar;
   - send the emails with `.ics`;
   - schedule the reminders;
   - send the webhooks.

## Scale

- Slot queries read one host's bookings in a range: index `(host_id, tstzrange)` via the GiST
  exclusion index.
- **Busy times from Google / Microsoft are cached** per calendar for 5–15 minutes, and refreshed
  by push notifications (Google watch channels, Graph subscriptions).
