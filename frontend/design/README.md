# Design

The tokens and general rules are in `guides/frontend.md`. This product's specifics:

- **Booking page:**
  - a centred card, max 1060 px, with three columns on desktop (summary 280 px | calendar |
    slots 240 px);
  - mobile is a single column: summary, then calendar, then slots, then form;
  - the host's brand colour (from settings) is the accent for selected days and slot buttons.
    Check its contrast and fall back to the default when it is too low.
- **Slot buttons:**
  - full width, 44 px tall, outlined;
  - clicking selects a slot and reveals a "Confirm" (Next) button inside it (Cal.com pattern),
    to avoid accidental picks.
- **Calendar days:**
  - circles with a 40 px hit area;
  - available days use bold text and a subtle filled background;
  - unavailable days are muted and not focusable;
  - today has a small dot.
- **Dashboard:**
  - calm and neutral;
  - booking rows grouped under sticky date headers;
  - status badges: pending = warning, cancelled = muted with strikethrough time.
- **Time formats:**
  - `Intl.DateTimeFormat` with the user's locale, and a 12h/24h toggle on the booking page;
  - durations are shown as "30 min" or "1 h 30 min".
