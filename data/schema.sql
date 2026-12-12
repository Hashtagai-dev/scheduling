-- scheduling: PostgreSQL 16 reference schema.
CREATE EXTENSION IF NOT EXISTS citext;
CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE OR REPLACE FUNCTION gen_uuid_v7() RETURNS uuid AS $$
  SELECT encode(set_bit(set_bit(overlay(uuid_send(gen_random_uuid()) PLACING
    substring(int8send(floor(extract(epoch FROM clock_timestamp()) * 1000)::bigint) FROM 3)
    FROM 1 FOR 6), 52, 1), 53, 1), 'hex')::uuid;
$$ LANGUAGE sql VOLATILE;

CREATE TABLE users (
  id                   uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  email                citext NOT NULL UNIQUE,
  username             citext NOT NULL UNIQUE CHECK (username ~ '^[a-z0-9][a-z0-9-]{1,38}$'),
  name                 text NOT NULL,
  time_zone            text NOT NULL,                       -- IANA, e.g. Europe/Lisbon
  week_start           smallint NOT NULL DEFAULT 1 CHECK (week_start BETWEEN 0 AND 6),
  created_at           timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE teams (
  id          uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  slug        citext NOT NULL UNIQUE,
  name        text NOT NULL,
  created_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE team_members (
  team_id  uuid NOT NULL REFERENCES teams(id) ON DELETE CASCADE,
  user_id  uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role     text NOT NULL CHECK (role IN ('owner','admin','member')),
  PRIMARY KEY (team_id, user_id)
);

CREATE TABLE schedules (
  id          uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  owner_id    uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name        text NOT NULL,
  time_zone   text NOT NULL,
  created_at  timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE users ADD COLUMN default_schedule_id uuid REFERENCES schedules(id) ON DELETE SET NULL;

CREATE TABLE availability_rules (
  id           uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  schedule_id  uuid NOT NULL REFERENCES schedules(id) ON DELETE CASCADE,
  day_of_week  smallint NOT NULL CHECK (day_of_week BETWEEN 0 AND 6),   -- 0 = Sunday
  start_time   time NOT NULL,
  end_time     time NOT NULL CHECK (end_time > start_time)
);
CREATE INDEX availability_rules_schedule_idx ON availability_rules (schedule_id, day_of_week);

CREATE TABLE date_overrides (
  id           uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  schedule_id  uuid NOT NULL REFERENCES schedules(id) ON DELETE CASCADE,
  date         date NOT NULL,
  start_time   time,                -- both null = unavailable all day
  end_time     time,
  CHECK ((start_time IS NULL AND end_time IS NULL) OR (end_time > start_time))
);
CREATE INDEX date_overrides_schedule_idx ON date_overrides (schedule_id, date);

CREATE TABLE event_types (
  id                     uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  owner_id               uuid REFERENCES users(id) ON DELETE CASCADE,
  team_id                uuid REFERENCES teams(id) ON DELETE CASCADE,
  slug                   text NOT NULL CHECK (slug ~ '^[a-z0-9][a-z0-9-]{0,62}$'),
  title                  text NOT NULL,
  description            text,
  lengths                int[] NOT NULL CHECK (cardinality(lengths) >= 1 AND 0 < ALL (lengths)),
  location               jsonb NOT NULL DEFAULT '{"type":"video","provider":"google_meet"}',
  minimum_notice_min     int NOT NULL DEFAULT 120 CHECK (minimum_notice_min >= 0),
  buffer_before_min      int NOT NULL DEFAULT 0 CHECK (buffer_before_min >= 0),
  buffer_after_min       int NOT NULL DEFAULT 0 CHECK (buffer_after_min >= 0),
  slot_interval_min      int CHECK (slot_interval_min > 0),
  booking_window_days    int NOT NULL DEFAULT 60 CHECK (booking_window_days > 0),
  max_per_day            int CHECK (max_per_day > 0),
  requires_confirmation  boolean NOT NULL DEFAULT false,
  seats                  int CHECK (seats > 1),
  price_cents            int CHECK (price_cents >= 0),
  currency               char(3),
  scheduling_type        text CHECK (scheduling_type IN ('collective','round_robin')),
  schedule_id            uuid REFERENCES schedules(id) ON DELETE SET NULL,
  questions              jsonb NOT NULL DEFAULT '[]',
  hidden                 boolean NOT NULL DEFAULT false,
  created_at             timestamptz NOT NULL DEFAULT now(),
  CHECK ((owner_id IS NULL) <> (team_id IS NULL)),
  CHECK ((team_id IS NULL) = (scheduling_type IS NULL))
);
CREATE UNIQUE INDEX event_types_owner_slug_uq ON event_types (owner_id, slug) WHERE owner_id IS NOT NULL;
CREATE UNIQUE INDEX event_types_team_slug_uq ON event_types (team_id, slug) WHERE team_id IS NOT NULL;

CREATE TABLE event_type_hosts (
  event_type_id  uuid NOT NULL REFERENCES event_types(id) ON DELETE CASCADE,
  user_id        uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  weight         int NOT NULL DEFAULT 100 CHECK (weight > 0),
  PRIMARY KEY (event_type_id, user_id)
);

CREATE TABLE bookings (
  id                uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  uid               text NOT NULL UNIQUE,                     -- public id in URLs
  event_type_id     uuid NOT NULL REFERENCES event_types(id),
  host_id           uuid NOT NULL REFERENCES users(id),
  start_at          timestamptz NOT NULL,
  end_at            timestamptz NOT NULL CHECK (end_at > start_at),
  blocked_start     timestamptz NOT NULL,                     -- start_at - buffer_before
  blocked_end       timestamptz NOT NULL,                     -- end_at + buffer_after
  status            text NOT NULL CHECK (status IN ('pending','confirmed','cancelled','rejected')),
  title             text NOT NULL,
  location          jsonb,
  answers           jsonb NOT NULL DEFAULT '{}',
  cancel_reason     text,
  cancelled_at      timestamptz,
  rescheduled_from  uuid REFERENCES bookings(id),
  payment_status    text CHECK (payment_status IN ('awaiting','paid','refunded')),
  hold_expires_at   timestamptz,                               -- unpaid holds
  calendar_sync     text NOT NULL DEFAULT 'pending' CHECK (calendar_sync IN ('pending','synced','failed','none')),
  created_at        timestamptz NOT NULL DEFAULT now(),
  CHECK (blocked_start <= start_at AND blocked_end >= end_at),
  CONSTRAINT bookings_no_overlap EXCLUDE USING gist (
    host_id WITH =, tstzrange(blocked_start, blocked_end, '[)') WITH &&
  ) WHERE (status IN ('pending','confirmed'))
);
CREATE INDEX bookings_host_start_idx ON bookings (host_id, start_at);
CREATE INDEX bookings_event_type_idx ON bookings (event_type_id, start_at);

CREATE TABLE attendees (
  id          uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  booking_id  uuid NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
  name        text NOT NULL,
  email       citext NOT NULL,
  time_zone   text NOT NULL,
  locale      text NOT NULL DEFAULT 'en',
  phone       text,
  token_hash  text NOT NULL UNIQUE,                            -- for cancel / reschedule links
  no_show     boolean NOT NULL DEFAULT false,
  created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX attendees_booking_idx ON attendees (booking_id);
CREATE INDEX attendees_email_idx ON attendees (email);

CREATE TABLE calendar_connections (
  id                       uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  user_id                  uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  provider                 text NOT NULL CHECK (provider IN ('google','microsoft','caldav')),
  account_email            citext NOT NULL,
  refresh_token_encrypted  bytea NOT NULL,
  status                   text NOT NULL DEFAULT 'active' CHECK (status IN ('active','needs_reconnect')),
  created_at               timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, provider, account_email)
);

CREATE TABLE calendars (
  id               uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  connection_id    uuid NOT NULL REFERENCES calendar_connections(id) ON DELETE CASCADE,
  external_id      text NOT NULL,
  name             text NOT NULL,
  check_conflicts  boolean NOT NULL DEFAULT true,
  is_destination   boolean NOT NULL DEFAULT false,
  watch_channel    jsonb,                                       -- { id, resourceId, expiresAt }
  UNIQUE (connection_id, external_id)
);

CREATE TABLE busy_times_cache (
  calendar_id  uuid NOT NULL REFERENCES calendars(id) ON DELETE CASCADE,
  range_start  timestamptz NOT NULL,
  range_end    timestamptz NOT NULL,
  busy         tstzrange[] NOT NULL,                            -- start/end only, never titles
  fetched_at   timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (calendar_id, range_start)
);

CREATE TABLE booking_references (
  booking_id   uuid NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
  kind         text NOT NULL CHECK (kind IN ('calendar','video')),
  provider     text NOT NULL,
  external_id  text NOT NULL,
  url          text,
  PRIMARY KEY (booking_id, kind)
);

CREATE TABLE scheduled_reminders (
  id            uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  booking_id    uuid NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
  channel       text NOT NULL CHECK (channel IN ('email','sms','whatsapp')),
  offset_min    int NOT NULL,                                   -- minutes before start
  send_at       timestamptz NOT NULL,
  job_id        text,
  sent_at       timestamptz,
  cancelled_at  timestamptz,
  UNIQUE (booking_id, channel, offset_min)
);
