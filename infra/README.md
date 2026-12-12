# infra/

General rules are in `guides/deploy.md`.

| Process | Notes |
|---|---|
| `web` | Angular SSR (public pages need it for speed and link previews) |
| `api` | Stateless |
| `worker` | pg-boss: confirmation flows, reminders (scheduled), calendar writes, channel renewals, hold expiry |

- **Local:** `docker compose` with `postgres:16` and `mailpit`. Google and Microsoft test OAuth
  apps use redirect URIs on localhost.
- **Seed:**
  - a host in `Europe/Lisbon` with Mon–Fri 9–17 and a day-off override;
  - 3 event types;
  - bookings around a daylight saving change.
- **Push webhooks** from Google and Microsoft need a public HTTPS URL. Use a tunnel
  (cloudflared) in development.
- **Time on servers:** keep the server's `TZ` = UTC. The code never relies on it.
- **Zone data:** keep Node / ICU updated. Zone rules change several times a year.
- **Alerts:**
  - reminder job lag over 2 min;
  - calendar write failures;
  - push channel renewal failures.
