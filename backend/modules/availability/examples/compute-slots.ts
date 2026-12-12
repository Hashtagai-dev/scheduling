// Reference: slot computation as a pure function. Availability is defined in local time in the
// schedule's IANA zone; everything else is UTC instants. Temporal handles daylight saving.
import { Temporal } from '@js-temporal/polyfill';

export interface WeeklyRule { dayOfWeek: number; start: string; end: string }  // 0 = Sunday, "09:00"
export interface DateOverride { date: string; start?: string; end?: string }     // no times = day off
export interface Interval { start: Temporal.Instant; end: Temporal.Instant }

export interface SlotInput {
  timeZone: string;
  rules: WeeklyRule[];
  overrides: DateOverride[];
  busy: Interval[];                 // bookings and external events, already in UTC
  lengthMin: number;
  slotIntervalMin?: number;
  bufferBeforeMin: number;
  bufferAfterMin: number;
  minimumNoticeMin: number;
  bookingWindowDays: number;
  from: Temporal.Instant;
  to: Temporal.Instant;
  now: Temporal.Instant;
}

export function computeSlots(input: SlotInput): Temporal.Instant[] {
  const earliest = laterOf(input.from, input.now.add({ minutes: input.minimumNoticeMin }));
  const latest = earlierOf(input.to, input.now.add({ hours: input.bookingWindowDays * 24 }));
  if (Temporal.Instant.compare(earliest, latest) >= 0) return [];

  const open = availableIntervals(input, earliest, latest);
  const blocked = input.busy.map((busy) => ({
    start: busy.start.subtract({ minutes: input.bufferAfterMin }),
    end: busy.end.add({ minutes: input.bufferBeforeMin }),
  }));
  const free = subtract(open, blocked);
  return cutIntoSlots(free, input, earliest);
}

/** Turns each local day's rules (or its override) into UTC intervals, date by date. */
function availableIntervals(input: SlotInput, from: Temporal.Instant, to: Temporal.Instant): Interval[] {
  const firstDay = from.toZonedDateTimeISO(input.timeZone).toPlainDate().subtract({ days: 1 });
  const lastDay = to.toZonedDateTimeISO(input.timeZone).toPlainDate();
  const overridesByDate = new Map(input.overrides.map((override) => [override.date, override]));
  const intervals: Interval[] = [];

  for (let day = firstDay; Temporal.PlainDate.compare(day, lastDay) <= 0; day = day.add({ days: 1 })) {
    const override = overridesByDate.get(day.toString());
    const dayOfWeek = day.dayOfWeek % 7; // Temporal: Monday = 1 … Sunday = 7
    const windows = override
      ? (override.start && override.end ? [{ start: override.start, end: override.end }] : [])
      : input.rules.filter((rule) => rule.dayOfWeek === dayOfWeek);

    for (const window of windows) {
      intervals.push({
        start: toInstant(day, window.start, input.timeZone),
        end: toInstant(day, window.end, input.timeZone),
      });
    }
  }
  return clip(intervals, from, to);
}

/** 'compatible': a skipped local time moves forward, a repeated one takes the earlier instant. */
function toInstant(day: Temporal.PlainDate, time: string, timeZone: string): Temporal.Instant {
  return day.toZonedDateTime({ timeZone, plainTime: Temporal.PlainTime.from(time) }).toInstant();
}

function cutIntoSlots(free: Interval[], input: SlotInput, earliest: Temporal.Instant): Temporal.Instant[] {
  const step = input.slotIntervalMin ?? input.lengthMin;
  const slots: Temporal.Instant[] = [];
  for (const interval of free) {
    let start = interval.start;
    while (Temporal.Instant.compare(start.add({ minutes: input.lengthMin }), interval.end) <= 0) {
      if (Temporal.Instant.compare(start, earliest) >= 0) slots.push(start);
      start = start.add({ minutes: step });
    }
  }
  return slots;
}

/** Removes every blocked interval from the open ones. Both lists may be unsorted. */
function subtract(open: Interval[], blocked: Interval[]): Interval[] {
  const sortedBlocked = [...blocked].sort((a, b) => Temporal.Instant.compare(a.start, b.start));
  const result: Interval[] = [];
  for (const interval of open) {
    let cursor = interval.start;
    for (const busy of sortedBlocked) {
      if (Temporal.Instant.compare(busy.end, cursor) <= 0) continue;
      if (Temporal.Instant.compare(busy.start, interval.end) >= 0) break;
      if (Temporal.Instant.compare(busy.start, cursor) > 0) result.push({ start: cursor, end: busy.start });
      cursor = laterOf(cursor, busy.end);
    }
    if (Temporal.Instant.compare(cursor, interval.end) < 0) result.push({ start: cursor, end: interval.end });
  }
  return result;
}

/**
 * Keeps intervals that reach into [from, to). The start is NOT moved to `from`, so slots stay on
 * the grid of the availability window (09:00, 09:30…); `cutIntoSlots` drops the early ones.
 */
function clip(intervals: Interval[], from: Temporal.Instant, to: Temporal.Instant): Interval[] {
  return intervals
    .map((interval) => ({ start: interval.start, end: earlierOf(interval.end, to) }))
    .filter((interval) => Temporal.Instant.compare(interval.end, from) > 0)
    .filter((interval) => Temporal.Instant.compare(interval.start, interval.end) < 0);
}

function laterOf(a: Temporal.Instant, b: Temporal.Instant) { return Temporal.Instant.compare(a, b) >= 0 ? a : b; }
function earlierOf(a: Temporal.Instant, b: Temporal.Instant) { return Temporal.Instant.compare(a, b) <= 0 ? a : b; }
