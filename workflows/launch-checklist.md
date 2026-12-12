# Launch checklist

- [ ] Slot tests pass across daylight saving changes in both directions, for host and guest in different zones (e.g. Lisbon host, São Paulo and Tokyo guests).
- [ ] Two parallel bookings of the same slot: one succeeds, one gets `SLOT_TAKEN` (tested).
- [ ] Google / Microsoft OAuth apps verified for production scopes. Tokens encrypted at rest.
- [ ] Cancel/reschedule links work without an account and cannot be guessed.
- [ ] Emails contain a correct `.ics` attachment (tested in Gmail, Outlook and Apple Calendar).
- [ ] Reminders are cancelled when a booking is cancelled or moved.
- [ ] SMS: sender registered for the countries used; opt-out works.
- [ ] Every screen has loading, empty, error and content states. Keyboard and contrast are
      checked.
- [ ] Backups with a tested restore. Error tracking, uptime checks and alerts on failed jobs.
- [ ] `guides/security.md` release checklist is done.
