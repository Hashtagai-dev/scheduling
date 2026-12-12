# 001: Time: instants in UTC, rules in local time with IANA zones

**Status:** accepted

| Data | Stored as |
|---|---|
| Booking start / end | `timestamptz` (UTC instant) |
| Weekly availability | `day_of_week` + `start_time` / `end_time` (`time`) + the schedule's `time_zone` (IANA) |
| Date override | `date` + times (or "unavailable") in the schedule's zone |
| User time zone | IANA name, detected at sign-up (`Intl.DateTimeFormat().resolvedOptions().timeZone`), editable |

**Conversion:**
- Use **Temporal** (or Luxon) to turn a local date and time in a zone into an instant.
- **Daylight saving edges:**
  - a local time that does not exist (spring forward) moves forward;
  - a repeated local time (fall back) takes the earlier instant.
  These are `disambiguation: 'compatible'` in Temporal.
- **The guest's zone** comes from the browser, can be changed in the picker, and is stored on
  the attendee for emails.
- **Emails and `.ics` files:** show the time in the recipient's zone, with the zone name
  ("10:00 Lisbon time"). The `.ics` uses UTC (`DTSTART:20260310T100000Z`).
- **Tests** cover the March and October changes in Europe, the US dates (which differ), and a
  zone without daylight saving (Asia/Tokyo).
