---
name: write-spec
description: Write a short spec (spec.md, plan.md, tasks.md) before building a new feature, screen, module or integration, even when the person did not ask for one. Use for anything bigger than a small fix.
---

# Write a spec before building

1. If the project has no `specs/000-foundation/`, ask the questions of the Blueprint's
   `start/questionnaire.md` first (one message, plain language, with defaults). Then write the
   foundation spec.
2. Create `specs/NNN-<feature>/` (next number, kebab-case name) and add a line to
   `specs/README.md`.
3. `spec.md`: why, user stories (P1, P2…) with Given/When/Then, requirements `FR-xxx`, edge cases,
   out of scope, success criteria.
   - No technology in this file.
   - Write `[NEEDS CLARIFICATION]` instead of guessing. Ask at most 3 questions, with options.
4. `plan.md`: approach, data, API, screens with their four states, background work, security, and
   the files to create or change. Take the choices from the Blueprint (`architecture/`, `data/`,
   `api/`, `backend/`, `frontend/`, `guides/`).
5. `tasks.md`: `- [ ] T001 [P] [US1] what (path)`, grouped by user story, in dependency order,
   with a checkpoint per story.
6. Build task by task. Tick each one when its check passes. If the plan changes, update `plan.md`
   and say so.

Templates and rules: `start/spec-driven.md` in the Blueprint.
