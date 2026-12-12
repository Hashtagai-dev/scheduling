# Security model

The baseline is in `guides/security.md`. What follows is specific to scheduling.

- **Public pages** (`/:user/:event`) show:
  - the host name and avatar;
  - the event title, length and description;
  - free slots.
  They never show busy event titles, other attendees or the host's email.
- **Guest actions without an account:**
  - The booking confirmation, reschedule and cancel pages use a random token per attendee
    (`/booking/:uid?token=`). Only the token's hash is stored.
  - The token expires when the meeting ends, plus 7 days.
- **Calendar credentials:**
  - Store the OAuth refresh tokens **encrypted** (AES-256-GCM with a key from the secret
    manager).
  - Ask for minimal scopes:
    - Google: `calendar.events` + `calendar.freebusy` or `calendar.readonly`;
    - Microsoft: `Calendars.ReadWrite`, `offline_access`.
  - Revoke the tokens when a calendar is disconnected.
- **Abuse:**
  - Rate-limit bookings per IP and per email (e.g. 5 per hour).
  - Add a CAPTCHA (Turnstile) after suspicious volume.
  - Block disposable email domains on paid or limited events (setting).
- **Webhooks out:** signed (HMAC), SSRF-safe client.
- **Personal data:**
  - Attendee data belongs to the host.
  - Export and deletion are available on request.
  - Booking answers may hold sensitive health data for clinics: encrypt the `answers` column
    when the questionnaire says clinics or health.
- **Calendar push endpoints** (`/calendars/google/notify`) validate the channel token and only
  trigger a refresh. They never trust the payload.
