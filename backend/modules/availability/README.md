# availability module

**Owns:** `schedules`, `availability_rules`, `date_overrides`, and **slot computation**.

- **Default schedule at onboarding:** Mon–Fri 09:00–17:00 in the user's detected zone.
- **Validation:** intervals of a day must not overlap; times are on 5-minute steps; the zone is
  a valid IANA name.
- `computeSlots` (`examples/compute-slots.ts`) is a **pure function**:
  - **input:** rules, overrides, busy intervals, event settings, `now` and the range;
  - **output:** UTC instants.
  - The service loads the inputs. That keeps the function fast to test.
- **Tests** (table-driven):
  - daylight saving changes both ways;
  - an override that closes the day;
  - an override that opens a weekend;
  - buffers touching existing bookings;
  - minimum notice crossing midnight;
  - a zone without daylight saving;
  - a guest whose date differs from the host's.
