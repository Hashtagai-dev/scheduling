---
name: timezone-tests
description: Write or extend the time-zone test matrix for slot computation and booking emails, covering daylight saving changes, zones without DST, date-line differences and guests in other zones. Use whenever availability, slots or reminders change.
---

# Time-zone test matrix

1. **Fix "now"** in every test. Inject `now` into `computeSlots`; never read the clock.
2. **Matrix** (table-driven), host rules Mon–Fri 09:00–17:00:

   | Host zone | Week | Expect |
   |---|---|---|
   | Europe/Lisbon | last week of March (spring forward) | 09:00 local each day; UTC moves from 09:00 to 08:00 |
   | Europe/Lisbon | last week of October (fall back) | 09:00 local; UTC moves from 08:00 to 09:00 |
   | America/New_York | second week of March | US date differs from the EU date |
   | Asia/Tokyo | any | no change, no DST |
   | Australia/Sydney | first week of April | southern hemisphere DST end |
3. **Guest views:**
   - host in Lisbon, guest in Pacific/Auckland: slots fall on the guest's next calendar day;
     the grouping by guest date is correct.
4. **Rule edges:**
   - an availability window that contains the skipped hour (01:00–03:00 on spring forward);
   - a window that contains the repeated hour.
5. **Emails and `.ics`:**
   - render the times for the recipient's zone with the zone name;
   - `.ics` times are in UTC.
6. Run the suite with `TZ=UTC` and with `TZ=Pacific/Kiritimati`, to prove the code does not
   depend on the server zone.
