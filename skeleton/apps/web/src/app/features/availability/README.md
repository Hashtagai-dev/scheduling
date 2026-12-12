# features/availability

Schedules editor: weekly hours + date overrides, in the schedule's zone.

- **Components:**
  - `weekly-hours-editor/` → `day-row/` → `time-range-row/`;
  - `date-overrides-list/` → `override-row/`;
  - `add-override-dialog/`;
  - `time-zone-select/` (shared with onboarding).
- **Times** are edited as local `HH:mm` strings. Never convert them to `Date` on the client.
- **Validation:** overlaps per day are shown inline before saving. The server validates again.
