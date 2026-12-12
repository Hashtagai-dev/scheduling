# event-types module

**Owns:** `event_types`, `event_type_hosts`.

- **Defaults** for new event types: 30 minutes, 2 h minimum notice, 60-day window, video location.
- `lengths`: one value (fixed), or several (the guest chooses).
- **Questions:** a JSON list of `{ id, label, type: text|textarea|select|checkbox|phone, required, options? }`, validated by Zod on both sides. Name and email are always asked.
- **Location:** `{ type: video|in_person|phone|guest_choice, provider?, address?, phone? }`.
- **Changes do not affect existing bookings** (they copy what they need: title, location).
