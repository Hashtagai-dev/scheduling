// Reference: creating a booking. The exclusion constraint is the real guard against double
// booking; the pre-check only gives a precise error message.
import { createHash, randomBytes } from 'node:crypto';
import { Temporal } from '@js-temporal/polyfill';
import { nanoid } from 'nanoid';

import { slotsService } from '../../availability/slots.service';
import { jobs } from '../../../shared/jobs';
import { db } from '../../../shared/db';
import { SlotNotAvailable, SlotTaken } from '../../../shared/errors';
import type { CreateBookingInput } from '@app/shared/contracts';

const EXCLUSION_VIOLATION = '23P01';

export async function createBooking(input: CreateBookingInput) {
  const eventType = await db.selectFrom('event_types').selectAll()
    .where('id', '=', input.eventTypeId).where('hidden', '=', false).executeTakeFirstOrThrow();

  const start = Temporal.Instant.from(input.start);
  const length = input.length ?? eventType.lengths[0];
  if (!eventType.lengths.includes(length)) throw new SlotNotAvailable();

  const hostId = await slotsService.freeHostFor(eventType, start, length); // undefined → not a valid slot
  if (!hostId) throw new SlotNotAvailable();

  const end = start.add({ minutes: length });
  const manageToken = randomBytes(24).toString('base64url');

  try {
    const booking = await db.transaction().execute(async (trx) => {
      const created = await trx.insertInto('bookings').values({
        uid: nanoid(16),
        event_type_id: eventType.id,
        host_id: hostId,
        start_at: new Date(start.epochMilliseconds),
        end_at: new Date(end.epochMilliseconds),
        blocked_start: new Date(start.subtract({ minutes: eventType.buffer_before_min }).epochMilliseconds),
        blocked_end: new Date(end.add({ minutes: eventType.buffer_after_min }).epochMilliseconds),
        status: eventType.requires_confirmation ? 'pending' : 'confirmed',
        title: `${eventType.title} with ${input.attendee.name}`,
        location: JSON.stringify(eventType.location),
        answers: JSON.stringify(input.answers ?? {}),
      }).returning(['id', 'uid', 'status']).executeTakeFirstOrThrow();

      await trx.insertInto('attendees').values({
        booking_id: created.id,
        name: input.attendee.name,
        email: input.attendee.email,
        time_zone: input.attendee.timeZone,
        phone: input.attendee.phone ?? null,
        token_hash: sha256(manageToken),
      }).execute();

      // Emails, calendar event, video link, reminders and webhooks run in the worker.
      const job = created.status === 'confirmed' ? 'bookings.confirmed' : 'bookings.requested';
      await jobs.send(job, { bookingId: created.id }, { trx });
      return created;
    });
    return { ...booking, start: start.toString(), end: end.toString(), manageToken };
  } catch (error) {
    if ((error as { code?: string }).code === EXCLUSION_VIOLATION) throw new SlotTaken();
    throw error;
  }
}

function sha256(value: string): string {
  return createHash('sha256').update(value).digest('hex');
}
