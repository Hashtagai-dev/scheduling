# Background work: queues, jobs, schedules, webhooks

**Read when:** an action is slow, calls a third party, sends email or notifications, processes
files, must retry, runs on a schedule, or reacts to a webhook.

## Decide: inline, queue, schedule or workflow?

Ask these in order. The first "yes" wins.

| Question | If yes |
|---|---|
| Must the user see the result **in this response**, and does it take < ~1 s and touch only your DB? | **Inline**, inside one DB transaction |
| Does it call an **external service** (email, SMS, push, payment provider, AI model, webhook out)? | **Queue job**. External calls fail, are slow and need retries. Never in the request |
| Does it take **> ~2 s** or process **files / media / bulk rows**? | **Queue job** + progress/status (`guides/ui-states.md`) |
| Must it happen **only if the DB change commits** ("order paid → send receipt")? | **Transactional outbox** → queue |
| Does it run **at a time** (daily digest, reminders 24 h before, trial ending)? | **Scheduled job** (cron in the queue system, not OS cron per server) |
| Is it a **multi-step process over hours/days** with waits, retries and compensation (onboarding drip, KYC review, long AI agents)? | **Durable workflow** (Temporal, Inngest, Trigger.dev) or a state machine table + jobs |
| Is it **incoming from a third party** (Stripe, GitHub, calendar)? | **Webhook endpoint**: verify, store, return 200 fast, process in a job |

Do **not** add a queue for: work under ~100 ms that touches only your DB; things the user must see
immediately; a project with no background needs yet. A queue is infrastructure to operate. Add it
the first time a row above says so.

## Choosing the queue technology

| Situation | Use | Why |
|---|---|---|
| Already on PostgreSQL, moderate volume (≤ thousands of jobs/min) | **pg-boss** (Node), **Oban** (Elixir), **good_job / Solid Queue** (Rails), **Procrastinate** (Python), **River** (Go) | Jobs share the DB transaction, so there is no extra infrastructure. This is the default. |
| High volume, many workers, rate limits, priorities, already have Redis | **BullMQ** (Node), **Sidekiq** (Rails), **Celery / RQ / Dramatiq** (Python), **Asynq** (Go) | Fast, mature, with dashboards |
| Cross-service events, fan-out to many consumers, replay | **Kafka / Redpanda**, **NATS JetStream**, cloud **SQS + SNS** / **Pub/Sub** | A log or stream, not a job queue. Use it only when you really have many services |
| Long-running, multi-step, human-in-the-loop | **Temporal**, **Inngest**, **Trigger.dev**, **Restate** | Durable execution with automatic retries and timers |
| Serverless (Vercel, Netlify, Cloudflare) | **Inngest / Trigger.dev / QStash**, **Cloudflare Queues** | No long-lived worker processes |

References:
- [BullMQ docs](https://docs.bullmq.io/)
- [pg-boss](https://github.com/timgit/pg-boss)
- [Sidekiq best practices](https://github.com/sidekiq/sidekiq/wiki/Best-Practices)
- [Transactional outbox](https://microservices.io/patterns/data/transactional-outbox.html)
- [Temporal](https://docs.temporal.io/)
- [Stripe webhooks](https://docs.stripe.com/webhooks)

## Rules every job follows

1. **Idempotent.** A job may run twice: retries, crashes, at-least-once delivery. Use a unique key:
   - `insert … on conflict do nothing`;
   - "already sent?" checks;
   - a provider `Idempotency-Key`.
2. **Small payload.** Pass ids, not objects (`{ orderId }`). The job re-reads fresh state from the
   DB.
3. **Retries with exponential backoff and a limit** (e.g. 5 attempts: 10 s → 1 min → 5 min → 30 min
   → 2 h). After the last one, the job goes to a **dead-letter / failed** state that someone can
   see and replay.
4. **Separate transient from permanent failures.**
   - Transient (timeout, 5xx, 429): throw, so the job retries.
   - Permanent (validation, 4xx, deleted record): mark it failed and do not retry.
5. **Timeouts** on every external call inside a job.
6. **Concurrency limits per provider.** Respect rate limits (e.g. email provider 10/s), using
   queue-level limiters.
7. **Observable.** Log the job id, attempt and duration. Use metrics for queue depth and failures.
   Alert when the failed count grows.
8. **Workers are separate processes**, scaled separately from the web/API process. They share the
   same code (same repo, different entrypoint).
9. **Never put secrets or personal data in job payloads or logs.** Use the record id.

## Transactional outbox (do this, not "save then publish")

Bug: `db.save(order); queue.add('send-receipt')`. If the process dies between the two calls, or
the transaction rolls back after publishing, the data and the job disagree.

Fix:
```
BEGIN
  INSERT INTO orders …
  INSERT INTO outbox (topic, payload, created_at) VALUES ('order.paid', '{"orderId": …}', now())
COMMIT
-- a relay (polling every ~1 s or LISTEN/NOTIFY) reads unsent outbox rows → enqueues → marks sent
```
With pg-boss, Oban, good_job or River, enqueue **inside the same transaction**. That is the outbox
for free.

## Webhooks in (from providers)

1. Read the **raw body**, then verify the **signature** with the provider SDK. Reject when it
   fails.
2. Store the event (`provider_event_id` UNIQUE) → this gives deduplication.
3. Return **2xx within a couple of seconds**. Do the work in a job.
4. In the job, **re-fetch the object from the provider** (or trust only the signed payload).
   Events arrive out of order and more than once.
5. Treat the provider as the source of truth for its objects: subscriptions, payments, calendar
   events.

## Webhooks out (you notify customers)

- Sign each payload: HMAC-SHA256 header with a timestamp (as Stripe does).
- Retry with backoff for up to ~24 h; after repeated failures, disable the endpoint.
- Keep a delivery log the customer can see and replay.

## Scheduled jobs

- Run schedules from the queue system: pg-boss `schedule`, BullMQ repeatable jobs, Sidekiq-cron,
  Celery beat. Not from OS cron on each server, because that duplicates the work when you scale.
- A scheduled job **enqueues** per-item jobs ("for each user due → enqueue reminder"). It does not
  do all the work in one long run.
- Store times in UTC and compute "9:00 in the user's timezone" explicitly.

## What the user sees

- Job started from a screen: show its status (`queued → processing → done / failed`) and a
  progress bar when it knows the progress.
- Done later: notify in-app and/or by email. Make failures visible with a **Retry** action.
