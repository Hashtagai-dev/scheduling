# e2e/

Playwright against a seeded stack.

**Journeys:**
- host sets availability Mon–Fri 9–17 Lisbon → guest in São Paulo sees the right hours → books → both get emails with `.ics`;
- two browsers book the same slot at once → one gets "This time was just taken";
- guest reschedules from the email link → old slot frees, new one is booked, reminders move;
- host connects Google Calendar → an existing busy event hides those slots;
- event requiring confirmation → host confirms → guest is notified.
