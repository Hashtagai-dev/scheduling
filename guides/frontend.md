# Frontend conventions and design system

**Read when:** building screens, components, forms, themes or navigation.

## Design direction: simple, modern, professional

Calm interfaces, in the spirit of Linear, Stripe, Vercel and GitHub. What that means here:
- **One accent colour.** Everything else is neutral: ink, muted text, borders and surfaces.
- **Spacing on a 4 px scale:** 4, 8, 12, 16, 24, 32, 48, 64. Generous white space. Content width
  ≤ 1200 px, text lines ≤ 75 characters.
- **Type:** one family (Inter, Geist or the system stack) and a small scale: 12 / 14 / 16 / 20 / 24 /
  32. Weights 400, 500 and 600.
- **Shape:**
  - Radius 6 to 12 px, the same value everywhere.
  - Borders 1 px in a soft neutral.
  - Shadows only for floating layers (menus, dialogs).
- **Motion:** 150 to 250 ms ease-out on state changes. Nothing loops on content. Respect
  `prefers-reduced-motion`.
- **Icons:** one set, one stroke style (Lucide, Heroicons or Phosphor), sized with text.
- **Light and dark themes** from the same semantic tokens.

## Tokens, never raw values

Declare semantic tokens once. Components use only the tokens:
- **Tailwind v4:** `@theme` in `styles.css`.
- **Other setups:** CSS variables.

| Token | Job |
|---|---|
| `--color-surface`, `--color-surface-subtle`, `--color-surface-raised` | backgrounds |
| `--color-ink`, `--color-muted` | text, secondary text |
| `--color-border` | dividers, inputs |
| `--color-accent`, `--color-accent-ink`, `--color-on-accent` | interactive elements |
| `--color-success`, `--color-warning`, `--color-danger` (+ `-subtle`) | status only, always paired with icon/text |
| `--radius`, `--shadow-overlay`, font tokens | shape and type |

Rules:
- **No hex values or default palette classes in components.** Write `bg-surface text-ink`, not
  `bg-white text-gray-900`.
- **The dark theme redefines token values** under `[data-theme='dark']` or `.dark`. Components do
  not change.
- **Check contrast:** text ≥ 4.5:1, large text and UI ≥ 3:1 (WCAG 2.2 AA).

## Components

Every screen is split into a page, feature components and shared primitives
(`guides/components.md`). Every repeated item in a list is a component.

## Component library

| Stack | Default | Notes |
|---|---|---|
| Angular | Own small kit in `shared/ui/` + Angular CDK (overlay, a11y, drag-drop) | Spartan/ui or PrimeNG unstyled when the app needs many complex widgets |
| React / Next.js | **shadcn/ui** (Radix primitives + Tailwind, code copied into the repo) | Base UI / React Aria for primitives; avoid heavy themed kits |
| Vue / Nuxt | shadcn-vue / Reka UI, or Nuxt UI | |
| Svelte | shadcn-svelte / Bits UI | |
| Mobile | see `start/stack.md` | |

The kit lives in `shared/ui/` (or `components/ui/`).
- **Primitives only:** button, input, select, dialog, menu, tabs, table, toast, skeleton,
  empty-state, error-state, badge, avatar, card.
- No API calls, no business rules: inputs in, events out.
- Variants go in a typed map (`Record<Variant, string>`), and classes are composed with `cn()`
  (clsx + tailwind-merge).

## Angular (default when the stack is Angular)

Follows the [Angular style guide](https://angular.dev/style-guide) and modern Angular (v20+).
- **Components:**
  - Standalone only.
  - `ChangeDetectionStrategy.OnPush` everywhere.
  - Zoneless (`provideZonelessChangeDetection()`).
- **Signals:**
  - `input()`, `output()`, `model()`, `signal()`, `computed()`, `linkedSignal()`, `effect()`
    (side effects only).
  - All declared `readonly`.
  - No `@Input()`/`@Output()` decorators. No manual `subscribe` for component state.
- **Data:** `resource()` / `httpResource()` for reads; services return Promises/Observables for
  writes.
- **Templates:**
  - Native control flow `@if`, `@for (…; track id)`, `@switch`.
  - `@defer` for heavy below-the-fold parts.
  - Template in its own `.html` file.
- **Files:** no `.component` suffix (`user-card.ts`, `user-card.html`, class `UserCard`). Keep
  `.service.ts`, `.routes.ts`, `.spec.ts`.
- **Routing:**
  - Lazy routes with `loadComponent` / `loadChildren`.
  - Titles in route data.
  - Guards and resolvers as functions.
- **Forms:**
  - Typed reactive forms, or Signal Forms where available.
  - Validation messages under fields.
- **DI:** `inject()`. Abstract classes as tokens when a layer must be swappable (repository
  contracts).
- **Styling:**
  - Tailwind v4 utilities.
  - A component `.css` file only for `:host` display fixes.
  - No `style=""` attributes.
- **SSR:** use `@angular/ssr` when SEO or first paint matters (public pages). Guard
  browser-only APIs with `afterNextRender` or `isPlatformBrowser`.
- **Tests:** Vitest. Playwright for e2e.

## React / Next.js (when chosen)

- **Next.js App Router:**
  - Server Components by default. Add `"use client"` only for interactivity.
  - Server Actions or route handlers for mutations.
  - Use `loading.tsx`, `error.tsx` and `not-found.tsx` per segment.
- **Data:**
  - Fetch on the server for the initial render.
  - TanStack Query for client-side cache and mutations.
  - Validate with Zod at every boundary.
- **Forms:** React Hook Form + Zod, or Server Actions with `useActionState`.
- **State:**
  - Prefer server state and URL state.
  - Local state with `useState`.
  - A small store (Zustand) only for cross-tree client state.
- **Files:** kebab-case filenames; one component per file; colocate tests and stories.
- **Tests:** Vitest + Testing Library; Playwright.

## Vue / Nuxt, SvelteKit (when chosen)

- **Vue / Nuxt:**
  - Composition API with `<script setup lang="ts">`.
  - Pinia only for shared client state.
  - `useFetch` / `useAsyncData` on Nuxt.
  - Feature folders as above.
- **SvelteKit:**
  - `+page.server.ts` `load` for data.
  - Form actions for mutations.
  - Runes (`$state`, `$derived`).

## Forms

- Labels are always visible: a placeholder is not a label.
- Mark the optional fields, not the required ones.
- Validate on blur and on submit; never block typing.
- On a server error, keep the values and focus the first invalid field.
- Use the right input types (`email`, `tel`, `number` with `inputmode`) and `autocomplete`
  attributes.
- Long forms: split into steps with a progress indicator, and save drafts.

## Navigation and layout

- **App shell:**
  - Sidebar (collapsible; a drawer on mobile).
  - Top bar with search, notifications and the user menu.
  - Content area with a page header: title, description, primary action at the right.
- **One primary action per screen.** Destructive actions are secondary and confirmed.
- **Tables:**
  - Sticky header; sortable columns.
  - Row actions in a menu.
  - Bulk actions appear when rows are selected.
  - Responsive: cards on mobile.
- **Toasts** for results of actions. **Inline messages** for errors that block the task.
- Every route has a real page. Use a placeholder page for screens that are not built yet. Never
  fake pages with `@if` chains.

## Accessibility (WCAG 2.2 AA)

- Use semantic HTML first: `button`, `a`, `nav`, `main`, `label`, `table`. Use ARIA only to fill
  gaps.
- Everything works with the keyboard:
  - visible focus ring;
  - focus trapped in dialogs and returned on close;
  - `Esc` closes overlays.
- Images have `alt`. Decorative art and canvas are `aria-hidden`.
- Never rely on colour alone. Touch targets are ≥ 24 px (44 px on mobile).
- Test with the keyboard only, and with a screen reader on the main flow.

## Internationalization

- All user-visible text goes through the i18n layer from day one when more than one language is
  planned:

  | Stack | i18n layer |
  |---|---|
  | Angular | `@angular/localize` or Transloco |
  | Next.js | next-intl |
  | Vue | vue-i18n |

- Dates, numbers and currency go through `Intl`. Never concatenate translated sentences.
