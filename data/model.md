# Data model

```
users 1─* schedules 1─* availability_rules · date_overrides
users 1─* calendar_connections 1─* calendars (selected for conflicts / destination)
users / teams 1─* event_types *─* hosts (event_type_hosts)
event_types 1─* bookings 1─* attendees
bookings 1─* scheduled_reminders · booking_references (external events)
```

| Entity | Key fields | Rules |
|---|---|---|
| **users** | `username` unique, `name`, `time_zone`, `week_start`, `default_schedule_id` | |
| **schedules** | `owner_id`, `name`, `time_zone` | A host may have several ("Summer hours") |
| **availability_rules** | `schedule_id`, `day_of_week` 0–6, `start_time`, `end_time` | Several intervals per day allowed. No overlaps (checked in the service) |
| **date_overrides** | `schedule_id`, `date`, `start_time`, `end_time` (both null = unavailable) | Replace the weekday rules for that date |
| **event_types** | `owner_id` or `team_id`, `slug`, `title`, `description`, `lengths` int[] (minutes; first = default), `location` jsonb, `minimum_notice_min`, `buffer_before_min`, `buffer_after_min`, `slot_interval_min`, `booking_window_days`, `max_per_day`, `requires_confirmation`, `seats`, `price_cents`, `currency`, `scheduling_type` (null/collective/round_robin), `schedule_id`, `questions` jsonb, `hidden` | Unique slug per owner |
| **event_type_hosts** | `event_type_id`, `user_id`, `weight`, `priority` | Team events |
| **bookings** | `uid` (public), `event_type_id`, `host_id`, `start_at`, `end_at`, `blocked_start`, `blocked_end`, `status`, `title`, `location`, `answers`, `cancel_reason`, `rescheduled_from`, `payment_status`, `calendar_sync` | Exclusion constraint (`decisions/002`) |
| **attendees** | `booking_id`, `name`, `email`, `time_zone`, `locale`, `phone`, `token_hash`, `no_show` | |
| **calendar_connections** | `user_id`, `provider`, `account_email`, `refresh_token_encrypted`, `status` | |
| **calendars** | `connection_id`, `external_id`, `name`, `check_conflicts`, `is_destination` | One destination per user |
| **booking_references** | `booking_id`, `kind` calendar/video, `external_id`, `url` | For updates and cancellations |
| **scheduled_reminders** | `booking_id`, `channel` email/sms, `send_at`, `job_id`, `sent_at`, `cancelled_at` | Unique `(booking_id, channel, offset)` |
