# References

What was studied to write this Blueprint, and what was taken. No code was copied.

| Source | Taken |
|---|---|
| [calcom/cal.com](https://github.com/calcom/cal.com) | Event type settings (length, slug, minimum notice, before/after buffers, slot interval, booking window, seats, requires confirmation). Schedules with weekday availability + date overrides. Collective and round-robin team events. Destination calendar. Busy times from connected calendars. Workflows for reminders |
| [Calendly API docs](https://developer.calendly.com/) | Public scheduling links, invitee cancel/reschedule URLs, webhook events (`invitee.created`, `invitee.canceled`) |
| [easyappointments](https://github.com/alextselegidis/easyappointments) | Services + providers model for businesses (clinic / salon) |
| [Temporal proposal](https://tc39.es/proposal-temporal/docs/) | `ZonedDateTime` and disambiguation for skipped / repeated local times |
| [IANA tz database](https://www.iana.org/time-zones) | Zones as names, rules change by date |
| [RFC 5545 iCalendar](https://datatracker.ietf.org/doc/html/rfc5545) | `.ics` attachments: UID, SEQUENCE for updates, METHOD:REQUEST / CANCEL |
| [Google Calendar API: freebusy](https://developers.google.com/calendar/api/v3/reference/freebusy/query), [push notifications](https://developers.google.com/calendar/api/guides/push) | Busy times query, watch channels that expire |
| [Microsoft Graph: getSchedule](https://learn.microsoft.com/graph/api/calendar-getschedule), [subscriptions](https://learn.microsoft.com/graph/api/resources/subscription) | Busy times and change notifications |
| [PostgreSQL exclusion constraints](https://www.postgresql.org/docs/current/rangetypes.html#RANGETYPES-CONSTRAINT) | No overlapping ranges per host, enforced by the database |
