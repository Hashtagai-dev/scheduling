# webhooks module

**Owns:** outgoing webhooks to the host's systems.

- **Events:** `booking.created`, `booking.confirmed`, `booking.cancelled`, `booking.rescheduled`, `booking.no_show`.
- **Payload:** booking `uid`, times in UTC, event type, attendees, answers.
- Signed with HMAC, retries with backoff, delivery log, SSRF-safe client.
