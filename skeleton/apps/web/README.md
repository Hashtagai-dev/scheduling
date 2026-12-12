# apps/web

Angular 20+:
- standalone components, zoneless, signals, OnPush;
- Tailwind v4 with semantic tokens;
- SSR only for public pages.

**Structure:** `core/` (singletons), `layout/` (the shell), `shared/ui/` (primitives),
`features/<domain>/` (routes, pages, components, data service).

**Rules:**
- Pages compose components. Repeated items are components. Every page has its four states.
- A feature never imports another feature. Shared code moves to `shared/` or `core/`.
