# features/booking-page

The public flow: profile → event → slot → form → confirmation, plus reschedule and cancel. It
is server-rendered.

```
booking-page/
├── booking-page.routes.ts
├── booking-page.store.ts     selected month/day/slot/length, guest zone (signals), slots per month
├── pages/host-profile/  pages/book-event/  pages/booking-confirmation/  pages/cancel-booking/
└── components/
    ├── event-summary/  length-picker/  month-calendar/  slot-list/  slot-button/
    ├── time-zone-select/  time-format-toggle/  booking-form/  selected-slot-summary/
    └── add-to-calendar-links/  reschedule-banner/
```

**Rules:**
- Times always come from the API as UTC. Format them with `Intl` in the guest's zone.
- On `SLOT_TAKEN`, go back to the slots, refresh, and show the banner.
- No private host data on these pages.
