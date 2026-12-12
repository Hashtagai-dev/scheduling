# Questionnaire: ask before building

**How to use it:**
- Ask in **one message**, in the person's language. The questions are written for people who
  have never programmed.
- Skip what the request already answers.
- ★ marks the default.
- Record the answers in `specs/000-foundation/spec.md`.

---

**1. Who takes bookings?**
- a) ★ Individual professionals, each with their own page (like Calendly)
- b) One business with several staff (clinic, salon)
- c) Both

→ b/c: teams with members, round-robin and a business page.

**2. What do people book?** Give 2–3 examples with their length ("30-minute consultation",
"1-hour haircut").

→ Seed event types. Tells whether lengths are fixed or chosen by the guest.

**3. Where does the meeting happen?** (choose all that apply)
- ★ Video call (Google Meet / Zoom / Teams)
- In person at an address
- Phone call
- The guest chooses

→ Conferencing integrations and location options per event type.

**4. Should bookings go straight in, or does someone approve them first?**
- a) ★ Straight in
- b) Approve first

→ b: `pending` status, with confirm and reject.

**5. Do people pay when booking?**
- a) ★ No
- b) Yes, the full price
- c) Yes, a deposit

→ b/c: Stripe Checkout, with the slot held for 15 minutes (`payments` module).

**6. Do you use Google Calendar or Outlook?**
- a) ★ Google
- b) Outlook / Microsoft 365
- c) Apple iCloud
- d) None

→ Calendar integrations to build first.

**7. Which reminders?**
- a) ★ Email 24 hours before
- b) Also SMS / WhatsApp
- c) None

→ The reminders job. b: Twilio or WhatsApp Business, with costs per message.

**8. Limits?** For example: "no bookings less than 4 hours ahead", "max 6 per day",
"15 minutes break between meetings", "only up to 60 days ahead".

→ Booking rules on the event type.

**9. What should the guest fill in?**
- a) ★ Name and email
- b) Also phone and custom questions

→ Booking questions on the event type.

**10. Can a time slot take more than one person?** (classes, webinars)
- a) ★ No
- b) Yes, up to N seats

→ b: seats per slot (`decisions/002` covers both).

**11. Should guests be able to cancel or move their booking themselves?**
- a) ★ Yes, up to N hours before
- b) No, they must contact you
