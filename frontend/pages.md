# Screens

Every screen lists its components (`guides/components.md`) and its states.

## Public booking flow (SSR, no account)

| Route | Components | Loading | Empty | Error |
|---|---|---|---|---|
| `/:user` | `HostHeader` (avatar, name, bio), `EventTypeList` → `EventTypeCard` (title, length, location icon) | SSR (no skeleton needed) | "No public events" | 404 page |
| `/:user/:event` | `BookingLayout`: left `EventSummary` (host, title, length options `LengthPicker`, location, description); middle `MonthCalendar` (days with free slots are bold; arrows; today marked); right `SlotList` → `SlotButton` (times in the guest's zone) + `TimeFormatToggle` (12h/24h) + `TimeZoneSelect` | Calendar shown at once; **skeleton slot buttons** while slots load; changing month keeps the old month dimmed until the new data arrives | Day without slots: "No times available on this day" + "Jump to next available" | Region error with Try again |
| same page, after picking a time | `BookingForm` (name, email, custom questions, notes), `SelectedSlotSummary` (date, time, zone, Change) | Submit button spinner | — | `SLOT_TAKEN`: back to the slot list with a banner and refreshed slots; field errors inline |
| `/booking/:uid` | `BookingConfirmation` (check icon, what / when / where, "Add to calendar" links: Google, Outlook, `.ics`), `ManageBookingActions` (Reschedule, Cancel) | Skeleton card | — | Invalid token: "This link is no longer valid" |
| `/booking/:uid/cancel` | `CancelBookingForm` (reason, confirm) | Button spinner | — | `CANCELLATION_CLOSED`: explains the deadline and shows the host's contact |
| `/:user/:event?rescheduleUid=` | Same booking page, with `RescheduleBanner` ("Rescheduling your meeting on …") | as above | | |

## Host dashboard

- **Shell:** `AppShell`, `Sidebar` (Event types, Bookings, Availability, Teams, Settings),
  `CopyLinkButton` for the public page.

| Route | Components | Loading | Empty | Error |
|---|---|---|---|---|
| `/event-types` | `EventTypeList` → `EventTypeRow` (title, `/user/slug`, length, `HiddenToggle`, `CopyLinkButton`, menu: duplicate, delete) | Skeleton rows | `EmptyState` "Create your first event type" | Region error |
| `/event-types/:id` | Tabs: **Setup** (`TitleSlugFields`, `LengthField`, `LocationPicker`, `DescriptionEditor`), **Availability** (`SchedulePicker` + preview), **Limits** (`NoticeField`, `BufferFields`, `WindowField`, `DailyLimitField`), **Questions** (`QuestionList` → `QuestionRow`, drag to reorder), **Advanced** (confirmation, seats, price), **Reminders**; sticky `SaveBar` | Skeleton form | — | Field errors; unsaved changes guard |
| `/availability/:id` | `ScheduleHeader` (name, zone), `WeeklyHoursEditor` → `DayRow` (toggle, `TimeRangeRow` × N, add, copy to all days), `DateOverridesList` → `OverrideRow`, `AddOverrideDialog` (calendar multi-select + hours or "unavailable") | Skeleton rows | — | Overlap error per day |
| `/bookings/:tab` | `BookingTabs` (Upcoming, Unconfirmed, Past, Cancelled), `BookingList` grouped by day → `BookingRow` (time in the host zone, attendee, event, location link, actions: reschedule, cancel, confirm / reject, no-show) | Skeleton rows | Per tab ("No upcoming bookings") | Region error |
| `/settings/calendars` | `CalendarConnectionList` → `ConnectionCard` (account, status, `CalendarCheckboxList`), `DestinationCalendarSelect`, `ConnectCalendarButtons` | Skeleton cards | "Connect a calendar so you are never double-booked" | `needs_reconnect` banner + Reconnect |
| `/onboarding` | `Stepper`: `UsernameStep`, `TimeZoneStep`, `ConnectCalendarStep` (skippable), `AvailabilityStep` | | | |

## UX rules

- **Always show the zone** next to times. The guest can change it, and the page remembers
  the choice.
- **The first available day is pre-selected** when the page opens.
- **Never show a full-page spinner** on the booking page. The calendar renders at once; only
  the slots area loads.
- **Keyboard:** arrow keys move between days in `MonthCalendar` (grid role); Enter picks.
