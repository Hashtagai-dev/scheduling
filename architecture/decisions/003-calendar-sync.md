# 003: Calendar integrations

**Status:** accepted

| Direction | How |
|---|---|
| **Read busy times** | Google `freebusy.query`; Microsoft `getSchedule`; CalDAV `REPORT` (free-busy or event list). Cached per calendar and day range (5–15 min) in `busy_times_cache` |
| **Refresh** | Google watch channels and Graph subscriptions call a webhook, which invalidates the cache. Channels expire (Google ~7 days, Graph ~3 days), so a job renews them. Fallback: polling every 10 min for active hosts |
| **Write bookings** | Create the event in the host's **destination calendar** with the guest as attendee, the description and the video link. Store `external_event_id` per booking. Update and delete on reschedule and cancel |
| **Conflict calendars** | The host chooses which calendars count as busy (work, personal…) |

**Failure handling:**
- A failed write retries with backoff.
- After the last retry, mark the booking `calendar_sync_failed` and notify the host. The
  booking stays valid.
- An expired or revoked token marks the connection `needs_reconnect` and shows a banner.

**Privacy:** only start and end times are stored from busy events. Titles never.
