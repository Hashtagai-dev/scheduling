# Componentize everything, write code a human would write

**Read when:** writing any UI, and before writing any non-trivial function, service or module.
This applies to every result produced with this Blueprint.

The person who opens this code next must understand it without asking. Small, well-named pieces
that each do one thing are easier to read, test, reuse and change, for people and for agents.

## Frontend: everything is a component

**Split a screen into components from the start.** A page (the routed screen) only composes: it
loads data, handles the four states and passes data down. It does not contain long markup.

```
features/invoices/
├── pages/invoice-list/            the routed screen: data + states + layout
│   ├── invoice-list.ts / .html
│   └── invoice-list.spec.ts
├── components/
│   ├── invoice-table/             presentational: rows in, events out
│   ├── invoice-status-badge/      one small visual concept
│   ├── invoice-filters/           the filter bar (emits a filter object)
│   └── invoice-empty/             the empty state of this feature
└── invoices.service.ts            data access + mapping
```

| Kind | Does | Does not | Lives in |
|---|---|---|---|
| **Page / container** | Gets route params, loads data, owns the loading, empty, error and content states, reacts to events | Long markup, styling details | `features/<x>/pages/` |
| **Feature component** | Renders one part of a feature from inputs, emits events | Fetch data, inject routers or global stores | `features/<x>/components/` |
| **UI primitive** | Button, input, dialog, table, badge, skeleton, empty-state… Generic and themeable | Know about any feature or the API | `shared/ui/` |
| **Layout** | Shell, sidebar, header, page header, grids | Feature content | `layout/` |

**When to extract a component (any of these is enough):**
- the markup has a name in the product's language ("status badge", "plan card", "member row");
- it appears twice, or will obviously appear again;
- the template passes ~80 to 100 lines, or the file passes ~150 lines;
- it has its own state or interaction (open/closed, hover menu, editing);
- it is a repeated item inside a `@for` / `.map()`: always a component (`<member-row>`).

**Component rules:**
- **One component per folder:** code, template, test, and styles only if needed.
- **Inputs in, outputs out.** Presentational components never call the API or navigate. They
  emit (`(remove)="…"`, `onRemove`), and the page decides what happens.
- **Name by what it is, not where it is:** `PlanCard`, not `PricingPageBox2`.
- **Small, explicit inputs:** pass `invoice` or `status`, not a giant `config` object.
  Variants are typed unions (`'primary' | 'secondary' | 'danger'`), not free strings.
- **Composition over options.** Use slots (`<ng-content>` / `children`) for custom content,
  instead of 15 boolean inputs.
- **One visual language:** every component uses the shared primitives and the design tokens.
  Never restyle a button inside a feature.
- **States inside components too.** Lists render their own empty state. Async buttons show their
  own spinner.

## Backend: small units with clear names

- **Controllers:** one per resource. They parse, call one service method and map the result.
  They never hold business rules.
- **Services:** one per use-case area. Each method is a use case: `inviteMember`,
  `cancelSubscription`. Methods longer than ~40 lines are split into private steps with names
  that read like a sentence.
- **Repositories:** queries only, named after what they return: `findActiveByOrg`,
  `countProjects`.
- **Shared logic** used by two modules goes into a small, named helper or domain function, never
  copied.
- **One file per concept.** No `utils.ts` with 30 unrelated functions: use `money.ts`,
  `slug.ts`, `dates.ts`.

## Readable code: what "looks human" means

Write code the way a careful senior engineer writes it for a colleague.

| Prefer | Avoid |
|---|---|
| `const overdueInvoices = invoices.filter(isOverdue)` | `const x = arr.filter(i => i.d < n && !i.p)` |
| Full, domain words: `subscription`, `member`, `invoiceTotal` | Abbreviations: `sub`, `mbr`, `invTot`, `tmp`, `data2` |
| Early returns and guard clauses | Pyramids of nested `if`/`else` |
| Named intermediate values for complex conditions: `const canInvite = isAdmin && seatsLeft > 0` | One long boolean expression inline |
| Plain `if`/`switch` | Nested ternaries, clever one-liners, chained `&&` for control flow |
| Explicit types at boundaries (function signatures, API contracts) | `any`, untyped objects passed around |
| One way of doing a thing across the project | Three different patterns for the same problem |
| Constants with names: `TRIAL_DAYS = 14` | Magic numbers and strings |
| Comments that explain **why** ("Stripe may send events twice") | Comments that repeat the code, or commented-out code |
| Functions that do one thing, named with a verb | `handle()`, `process()`, `doStuff()` |
| Consistent file and symbol names (`member-row.ts` → `MemberRow`) | Mixed conventions in the same folder |
| Code ordered top-down: public API first, helpers below | Helpers scattered before the main logic |

**Avoid confusion:**
- Do not reuse a variable for a different meaning. Do not shadow names.
- Do not mix concerns in one function (validation + DB + email). Use separate, named steps.
- Keep related code together, so a reader does not jump across 6 files for one feature.
- Make errors explicit and specific: `throw new PlanLimitReached('projects')`, not
  `throw new Error('error')`.
- Keep formatting automatic (Biome/Prettier/Ruff/gofmt). Never argue with the formatter.
- When something is surprising (a workaround, an ordering requirement), write one short comment
  with the reason and a link.

## Check before you finish

- [ ] No page or component passes ~150 lines of code or ~100 lines of template without a reason.
- [ ] Every repeated item and every named UI concept is its own component.
- [ ] Presentational components have no API calls and no navigation.
- [ ] Names are full words from the product's language. No abbreviations, no `data`, `info`,
  `temp`.
- [ ] No nested ternaries, no functions over ~40 lines, no `any`.
- [ ] A new developer could find where each thing lives from the folder READMEs alone.
