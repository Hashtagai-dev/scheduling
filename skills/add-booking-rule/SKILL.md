---
name: add-booking-rule
description: Add a new booking constraint to event types (e.g. "max 3 per week", "only first Monday", "no bookings on holidays", "minimum gap between bookings with the same guest") so slots, booking validation and the UI stay consistent.
---

# Add a booking rule

1. **Classify the rule:**
   - It removes **time** (holidays, a gap after meetings) → an input of `computeSlots` (more
     blocked intervals).
   - It limits **counts** (per day, week or guest) → a filter after computing the slots, using
     counts loaded by the slots service.
   - It is about **who** books (email domain, an existing customer) → a validation in
     `createBooking` only.
2. **Data:** a column on `event_types` (with a `CHECK`), plus the Zod contract.
3. **Server:**
   - implement the rule in the pure slot function, or in the slots service, with
     **table-driven tests**: the edges, and a daylight saving week;
   - re-check it in `createBooking` → a specific error code.
4. **UI:**
   - a field in the event type editor's **Limits** tab, with plain-language help text
     ("Guests can't book more than 3 times per week");
   - the booking page explains why there are no slots when the rule hides all of them.
5. Make sure the rule cannot be bypassed through the API (reschedule uses the same path).
