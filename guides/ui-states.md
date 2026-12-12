# Screen states: loading, empty, error, content

**Read when:** building or changing any screen or component that shows data, or any button that
starts work.

Every screen that shows data has four states: **loading, empty, error, content**. A screen that
only renders the happy path is not finished. Most "it looks broken" bugs come from the three
states nobody designed.

## Choosing the loading indicator

Thresholds from Nielsen Norman Group:
- [Skeleton screens 101](https://www.nngroup.com/articles/skeleton-screens/)
- [Progress indicators](https://www.nngroup.com/articles/progress-indicators/)

| Expected wait | What it is | Use | Never |
|---|---|---|---|
| Under 1 s | anything | **No indicator.** Delay showing it by ~300 ms so fast loads never flash. | A skeleton that flashes for 200 ms |
| 1 to 10 s, **whole page or large region** with known layout | list, table, feed, profile, dashboard | **Skeleton**: grey blocks shaped like the real content | A "frame-only" skeleton (header + empty body): it reads as broken |
| 2 to 10 s, **one small module** or a **button action** | save, send, a single card, a video | **Spinner** inside the element that is working; disable it and keep its size | A full-page overlay spinner for a button click |
| Over 10 s, or a **process** | upload, import, export, video processing, AI generation, "3 of 50" | **Progress bar** with percent or step count, an estimate and a **Cancel** where possible | A skeleton (it hides that something is still working) |
| Minutes or more | reports, bulk jobs, transcoding | **Background job**: say "We'll notify you", show its status in a list, notify when done (`guides/async-work.md`) | Keeping the user on a spinner |
| Streaming text (AI answers) | chat, generation | **Stream tokens** as they arrive; a small "thinking" indicator only until the first token | A spinner until the whole answer is ready |

More rules:
- **Skeletons mirror the final layout:** same rows, same heights, same columns. This avoids layout
  shift. Animate gently (a soft pulse or a slow shimmer), and stop the animation under
  `prefers-reduced-motion`.
- **Refetching existing data:** keep showing the old data with a subtle indicator (a thin top bar
  or a small spinner by the title). Never blank the screen to reload it.
- **Navigation between pages:** a thin route-progress bar at the top. Each page owns its own
  skeleton.
- **Do not show "Don't click twice" messages.** Show that the first click was accepted: disable
  the button, show a spinner, use optimistic UI.
- **Skeletons do not replace performance work.** If a list takes 4 s, fix the query (see
  `guides/data-fetching.md`).

## Optimistic UI

Use it when the action almost always succeeds and is easy to undo: like, star, mark as read,
reorder, rename, toggle, move a card on a board, send a chat message.

1. Update the screen at once.
2. Send the request.
3. On failure: roll back, show a short toast with **Retry**, and keep what the user typed.

Never use it when the result needs the server's answer: payments, bookings with limited slots,
anything with money, permissions or stock. Use a button spinner and wait.

## Empty states

An empty state is a screen that has to work, not an error. It answers three questions: what will
appear here, why it is empty, and what the user can do now.

| Kind | Example copy | Action |
|---|---|---|
| First use | "No projects yet. Projects group your tasks." | Primary button: "Create project" |
| No results | "No results for "abc"." | "Clear filters" |
| Cleared / done | "All caught up." | none |
| No permission | "You don't have access to this workspace." | "Ask an admin" |

## Error states

| Error | Show | Never |
|---|---|---|
| Field validation | Message under the field, in plain words; keep what the user typed | A toast for a field error |
| Action failed (save, send) | Inline message or toast with **Retry**; keep the user's input | Losing the form content |
| Region failed to load | The region shows "Couldn't load X" + **Try again**; the rest of the page still works | A blank page |
| Whole page failed | Page-level error with **Try again** and a way back | A stack trace |
| Offline | A slim banner "You're offline, changes will sync" (if the app supports it) | Silent failure |
| 401 | Send to sign-in, then return to the same page | Losing the user's place |
| 403 / 404 on private data | "Not found" (do not reveal that it exists) | "You are not allowed to see Project X" |

Error copy is human: say what happened and what to do next. Never show raw server messages, codes
or stack traces. Log the technical detail; show a reference id if support needs one.

## Implementation by stack

The pattern is always the same: one state value with four cases, and the template renders exactly
one of them.

- **Angular 20+:**
  - Load data with `resource()`/`httpResource()`. Its `status()`, `isLoading()`, `error()` and
    `value()` map to the four states.
  - In the template, use `@if` / `@else if`, or a small reusable directive such as
    `*contentState`.
  - Show skeletons as dedicated components (`<app-list-skeleton rows="8" />`).
  - For lists that load as they come into view, use `@defer (on viewport) { … } @placeholder { … }`.
- **React / Next.js:**
  - Client data: TanStack Query (`isPending`, `isError`, `data`, `isFetching` for refetch).
  - Next.js App Router: `loading.tsx` (shows a skeleton through Suspense) and `error.tsx` (error
    boundary with `reset()`). Use `<Suspense fallback={<Skeleton/>}>` around slow server
    components.
  - Optimistic updates: `useOptimistic`, or TanStack Query's `onMutate` rollback.
- **Vue / Nuxt:**
  - `useAsyncData` / `useFetch` give you `status` (`idle | pending | success | error`).
  - TanStack Vue Query is the equivalent of the React library.
- **SvelteKit:** `{#await}` blocks, or streamed promises from `load`.
- **Flutter:**
  - A sealed class `Loading | Empty | Failure | Data`, rendered with a `switch`.
  - Package `skeletonizer` for skeletons.
- **React Native / Expo:** TanStack Query, plus skeleton components built from `Animated` or
  Reanimated. Respect reduced motion with `AccessibilityInfo`.

## Accessibility

- Mark the region that is loading with `aria-busy="true"`.
- Give spinners an accessible label ("Saving…").
- Announce results of async actions politely with `role="status"`.
- Never rely on colour alone to show an error: add an icon and text.
- Move focus to the error summary when a form submit fails.
