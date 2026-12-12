# teams module

**Owns:** `teams`, `team_members`, and the team logic for event types.

- **Collective:** a slot is free only when **every** host is free. The booking is created for the first host, and the others are added as attendees with their own calendar events. Simplest: one booking per host, linked by a `group_uid`.
- **Round-robin:** the slot is free when **any** host is free. Pick a host:
  1. the least bookings in the current period (weighted by `weight`);
  2. then the longest since their last booking.
  On `SLOT_TAKEN`, try the next host.
- Team pages: `/team/:slug` and `/team/:slug/:event`.
