# guides/

Cross-cutting engineering guides. They are the same in every Hashtag AI Blueprint, so a project
built from several Blueprints follows one standard. Open a guide only when the task touches its
topic; each guide starts with **Read when**.

| Guide | Read when |
|---|---|
| `ui-states.md` | Any screen with data, any button that starts work: skeleton vs spinner vs progress, empty and error states, optimistic UI |
| `async-work.md` | Slow work, external calls, email, files, retries, schedules, webhooks: queue or not, which queue, outbox |
| `data-fetching.md` | Lists, pagination, search, caching, real-time (polling / SSE / WebSocket), performance |
| `frontend.md` | Screens, components, design tokens, forms, navigation, accessibility, by framework |
| `backend.md` | API design, modules, migrations, configuration, logging, by language |
| `security.md` | Auth, permissions, personal data, payments, files, AI features, release checklist |
| `components.md` | **Always, when writing code:** componentize every screen, small units, human-readable code that avoids confusion |
| `code-style.md` | Naming, file size, folder READMEs, layering, tests |
| `deploy.md` | Environments, CI, Docker, hosting choice, production must-haves |

The Blueprint's own folders (`architecture/`, `data/`, `api/`, `backend/`, `frontend/`) win over
these guides when they disagree. They are specific to the product.
