# Code style and project conventions

**Read when:** starting a project, creating files or folders, or reviewing code.

These conventions come from production codebases that follow Clean Architecture, plus widely used
style guides:
- [Angular style guide](https://angular.dev/style-guide)
- [Google TypeScript style](https://google.github.io/styleguide/tsguide.html)
- [PEP 8](https://peps.python.org/pep-0008/)
- [Effective Go](https://go.dev/doc/effective_go)
- the [Rails conventions](https://rubyonrails.org/doctrine)
- *Clean Code* and *Clean Architecture* (R. C. Martin)

Componentization and readability rules are in `guides/components.md`. Read it together with this
file.

## Universal rules

- **TypeScript `strict`** (or the strictest mode of the language). No `any`; use `unknown` and
  narrow it.
- **Names:**
  - Say what things are: `invoiceTotal`, `isExpired`, `sendInvitation()`.
  - No `data`, `info`, `manager`, `helper`, `utils2`.
  - Booleans read as questions: `isActive`, `hasAccess`, `canEdit`.
- **Small units:**
  - A function does one thing.
  - A file holds one main concept.
  - Soft limits: function ~40 lines, file ~200 lines, template ~100 lines. Split when a unit is
    hard to name.
- **Early returns** instead of deep nesting. No `else` after `return`.
- **Comments explain _why_**, not what. Delete commented-out code.
- **Errors:** throw typed or domain errors in the core, translate them at the edge (HTTP, UI).
  Never swallow an error silently.
- **No magic values:** name constants. Put configuration in validated environment variables, read
  once at startup.
- **Dates:** store them in UTC and format them at the edge, in the user's locale and timezone.
- **Money:** integer minor units (cents) or `numeric`/`Decimal`, plus the currency. **Never
  float.**
- **Ids:** UUIDv7 or ULID for public ids (sortable, not guessable). Never expose auto-increment ids
  in URLs of private data.
- **One formatter and one linter per language, run in CI:**

  | Language | Formatter and linter |
  |---|---|
  | TypeScript | Biome (or ESLint + Prettier) |
  | Python | Ruff |
  | Go | gofmt + golangci-lint |
  | Rust | rustfmt + clippy |
  | Ruby | RuboCop |
  | Dart | `dart format` + `flutter analyze` |

- **Commits:** Conventional Commits (`feat:`, `fix:`, `refactor:`, `docs:`, `test:`, `chore:`).

## Folders explain themselves

- **Every folder has a `README.md`:** what belongs here, what does not, the conventions, and an
  example file to copy. Keep it short (5 to 30 lines).
- **Group by feature (vertical slice), not by file type**, once the project has more than a
  handful of screens:
  - `features/billing/{pages,components,billing.service.ts,billing.routes.ts}`
  - not `components/` + `services/` + `pages/` at the root.
- **A feature never imports another feature.** Share through `shared/` (UI, pure utilities) or
  `core/` (app-wide singletons: API client, auth, interceptors, config).
- **Each module or package exposes a public API** (`index.ts`, `__init__.py`, Go package exports).
  Nothing imports its internals.
- **Use path aliases** instead of `../../../`: `@core/*`, `@shared/*`, `@features/*`, or `@app/*`.

## Layering inside a backend module

```
<module>/
├── README.md               what the module owns; its public API; its events
├── <module>.controller     HTTP/RPC edge: parse, validate, call the service, map errors. No business rules
├── <module>.service        use cases: business rules, transactions, permissions
├── <module>.repository     data access only: queries, no rules
├── dto/ (or schemas/)      request/response shapes + validation
├── domain/ (when rules are rich)  entities, value objects, pure functions
└── <module>.spec / tests/  tests next to the code
```

Dependencies point inward: controller → service → repository. The service never imports HTTP
types. The repository never decides permissions.

## Layering inside a frontend feature

```
features/<feature>/
├── README.md
├── <feature>.routes.ts      lazy routes of this feature
├── pages/<page>/            one routed screen each: composes components, owns the 4 states
├── components/<component>/  presentational pieces used only by this feature
├── data/ (or <feature>.service.ts)  API calls + mapping DTO → model; no UI
└── state/ (only if needed)  signals/store for state shared by several pages of the feature
```

For a large domain shared by several apps, go one level further (as in Clean Architecture):
`domain/` (models, abstract repositories, use cases) → `data/` (DTOs, mappers, HTTP
implementations) → `application/` (state + facade). The app only talks to the facade.

## Tests

Test the logic that would hurt if it broke. Do not chase coverage numbers.

| Layer | Test | Tooling (TS / Py / Go / Ruby) |
|---|---|---|
| Pure domain rules, mappers, calculations | Unit, many | Vitest / pytest / `go test` / RSpec |
| Services with DB | Integration with a real DB (Testcontainers or a test schema), few mocks | Testcontainers, pytest fixtures |
| HTTP contract | Request-level tests per endpoint: status codes, validation, permissions (another tenant gets 404) | supertest, httpx, httptest |
| Screens | Component tests for states and interactions | Testing Library, Angular TestBed |
| Critical journeys | E2E, a handful: sign up, pay, the core action | Playwright |

- A project with no tests should fail CI loudly. Do not use `passWithNoTests`.
- Test names read as behaviour: `rejects booking when slot is taken`.
- Never test against production data or real payment, email or SMS providers. Use sandboxes and
  fakes.
