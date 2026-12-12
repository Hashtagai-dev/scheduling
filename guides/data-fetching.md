# Data fetching, lists, caching and real-time

**Read when:** building lists, search, filters, dashboards, anything live, or when a page is slow.

## Lists and pagination

| Situation | Use | Why |
|---|---|---|
| Tables in admin/back-office, the user jumps to page N, total count matters | **Offset** (`?page=3&pageSize=25`) + total | Simple. Fine up to ~100k rows with an index on the sort column |
| Feeds, activity, chat history, large or fast-changing data, infinite scroll, public APIs | **Cursor / keyset** (`?after=<opaque cursor>&limit=25`) | Stable under inserts; O(1) per page. `WHERE (created_at, id) < ($1, $2) ORDER BY created_at DESC, id DESC` |
| Search results | Cursor or offset from the search engine (`search_after` in Elasticsearch/OpenSearch, Meilisearch offset) | The engine decides |
| Small fixed sets (< 200 items: countries, plans, tags) | Load all, filter on the client | Less code, faster UX |

UI choice:
- **Infinite scroll:** for feeds and browsing (social, photos, chat). Keep the scroll position when
  the user goes back.
- **"Load more" button:** when the page has a footer, or when users compare items.
- **Numbered pages:** for tables, search results people return to, and admin work.
- Always cap `limit` on the server (e.g. max 100). Always have a deterministic sort (add `id` as the
  tiebreaker).

## Search and filters

- Put filters, sort, page and query **in the URL** (`?status=open&sort=-created`), so they survive
  share, refresh and back.
- **Debounce** typing (250 to 300 ms). **Cancel** stale requests: `AbortController`, `switchMap`,
  or TanStack Query keys.
- Search engine by size:

  | Scale | Use |
  |---|---|
  | < 100k rows, simple | PostgreSQL `ILIKE` with a `pg_trgm` index |
  | Better ranking | PostgreSQL full-text (`tsvector` + GIN) |
  | Typo tolerance, facets, instant search | **Meilisearch** or **Typesense** |
  | Very large or log-like data | **OpenSearch / Elasticsearch** |
  | Meaning, not words | **pgvector** (embeddings) |

  Index asynchronously through a job (`guides/async-work.md`).

## Caching

Layers, from cheapest to hardest to keep correct:

1. **HTTP caching** for public, rarely changing data: `Cache-Control: public, max-age=…,
   stale-while-revalidate=…`, plus ETag. Static assets get hashed names and
   `max-age=31536000, immutable`.
2. **Client cache** (TanStack Query, Angular `resource` + a store, SWR):
   - Use stale-while-revalidate.
   - Invalidate the affected keys after every mutation.
3. **Server cache** (Redis, in-memory LRU) only for measured hot paths. Pick the key, the TTL and
   the **invalidation event** before you add it.
4. **CDN** for public pages and media.

Never cache per-user private data in a shared cache without the user/tenant in the key. Never put
private responses behind `public` cache headers.

## Real-time: polling vs SSE vs WebSocket

| Need | Use |
|---|---|
| Data changes every few minutes; freshness of ~30 s is fine | **Polling** (or refetch when the window regains focus). Simplest, no extra infrastructure |
| Server → client stream only (notifications, progress, AI token stream, live dashboard) | **Server-Sent Events (SSE)**: plain HTTP, reconnects by itself, works through proxies |
| Two-way, low latency (chat, typing indicators, presence, multiplayer cursors, games) | **WebSocket** (Socket.IO, ws, Phoenix Channels, Action Cable, Centrifugo) |
| Collaborative editing of the same document | **CRDT** (Yjs, Automerge) over WebSocket, e.g. Hocuspocus or y-websocket. Do not invent operational transforms |
| Managed, no servers | Pusher, Ably, Supabase Realtime, Liveblocks (collaboration) |

Real-time rules:
- **Scaling to more than one server:** fan out through Redis pub/sub or NATS, or every server only
  sees its own clients.
- **Authenticate the connection.** Authorize **every subscription** (room, channel, document), not
  just the connect.
- **After a reconnect, re-sync from the API** using the last seen id or cursor. Events can be lost.
- The database stays the source of truth. A real-time push is a hint to refetch or a small patch.

## Performance must-haves

- **Every foreign key and every column in a `WHERE` or `ORDER BY` of a hot query has an index.**
  Check with `EXPLAIN ANALYZE`.
- **No N+1 queries:** use joins, `IN (…)` batching, DataLoader, `include`/`with`, or
  `select_related`.
- **Select only the columns you need** for lists. Do not send 50 fields to render 4.
- **Images:**
  - Responsive sizes (`srcset`), modern formats (AVIF/WebP) and lazy loading below the fold.
  - Fix width and height to avoid layout shift.
  - Use `NgOptimizedImage` in Angular and `next/image` in Next.js.
- **Lazy-load routes and heavy widgets** (editors, charts, maps, 3D).
- **Budgets:** initial JS < ~200 kB gzip for content apps. Core Web Vitals targets: LCP < 2.5 s,
  INP < 200 ms, CLS < 0.1.
