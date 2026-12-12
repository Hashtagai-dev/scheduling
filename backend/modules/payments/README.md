# payments module

**Owns:** paid bookings.

1. Create the booking with `payment_status = awaiting` and `hold_expires_at = now + 15 min` (it blocks the slot).
2. Create a Stripe Checkout Session with `metadata.bookingUid`.
3. The webhook `checkout.session.completed` sets `paid` and runs the confirmed flow.
4. Job `bookings.expire-unpaid` cancels holds that expired.

- **Refund policy:** full refund when cancelled more than N hours before, otherwise none. This is configured per event type and applied through the Stripe refunds API in the cancel job.
- Webhook rules are as in `#saas-starter`: verify the signature, store, then process in a job.
