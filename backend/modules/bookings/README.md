# bookings module

**Owns:** `bookings`, `attendees`, and the manage tokens.

- `create` (`examples/create-booking.ts`):
  1. Re-validate the single slot.
  2. Insert, relying on the exclusion constraint.
  3. Create the attendee with a token.
  4. Enqueue `bookings.confirmed`, or `bookings.requested` when confirmation is required.
- **`uid`:** a short random id (`nanoid(16)`) for URLs. The internal `id` is never exposed.
- **Cancel:**
  - set `status = cancelled`, `cancelled_at` and the reason (this frees the slot);
  - enqueue `bookings.cancelled` (emails with a `.ics` CANCEL, delete the calendar event,
    cancel the reminders, webhooks).
- **Reschedule:** in one transaction, insert the new booking (`rescheduled_from = old.id`) and
  cancel the old one. The calendar event is **updated** (same external id, `SEQUENCE + 1`), not
  recreated.
- **Confirm / reject** (pending): confirm triggers the confirmed flow. Reject frees the slot
  and emails the guest.
- **Seats:** see `decisions/002`.
