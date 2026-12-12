# Workflow: new project from this Blueprint

1. **Questionnaire** (`start/questionnaire.md`). Record the answers in
   `specs/000-foundation/spec.md`.
2. **Foundation:**
   - Pick the stack (`start/stack.md`).
   - Scaffold with the official generators.
   - Copy the skeleton READMEs (skill `folder-readmes`).
   - Set up lint, format, tests, CI and docker compose.
3. **Data:** migrations from `data/schema.sql`, plus a seed with realistic sample data.
4. **Slices, in order.** Each one is a spec, then tasks, then verification (`start/spec-driven.md`):
   1. Auth, onboarding with time zone, username.
   2. Event types + weekly availability + date overrides.
   3. Slot computation (with tests across daylight saving changes).
   4. Public booking page + create booking + confirmation emails with `.ics`.
   5. Cancel and reschedule links.
   6. Google and Microsoft calendar: busy times + write bookings + video links.
   7. Reminders (email, then SMS).
   8. Optional: requires confirmation, paid bookings, teams (round-robin / collective), routing forms, webhooks.
5. **Verify each slice:**
   - lint, test, build;
   - open every screen in its four states;
   - test permissions with a second user.
6. Then `launch-checklist.md`.
