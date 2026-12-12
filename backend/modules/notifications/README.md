# notifications module

**Owns:** emails, `.ics` files, reminders and SMS.

- **Emails:**
  - Sent by jobs: booking confirmed (host + guest), requested (host), confirmed after approval,
    rejected, cancelled, rescheduled, reminders.
  - Each one is shown in the **recipient's zone and language**, with the zone name.
- **`.ics`** (`examples/booking-ics.ts`):
  - `UID = <booking uid>@<domain>`, the same across updates;
  - `SEQUENCE` increments on each change;
  - `METHOD:REQUEST` for new and updated events, `METHOD:CANCEL` for cancellations.
- **Reminders:**
  1. On confirm, insert `scheduled_reminders` rows from the event settings (e.g. 24 h and 1 h
     before).
  2. Schedule a job with `startAfter = send_at` and a singleton key `reminder:<id>`.
  3. The job re-checks that the booking is still confirmed and unchanged before sending.
  4. On cancel or reschedule, mark the reminders cancelled and cancel their jobs.
- **SMS / WhatsApp:**
  - Twilio. Phone numbers in E.164 format.
  - Opt-out keywords are handled.
  - Cost alerts.
