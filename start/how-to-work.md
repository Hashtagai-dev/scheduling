# How to work with this Blueprint

These rules apply to every request that uses this Blueprint. They exist to give the person
professional results while spending as few tokens as possible.

## 1. Read little, in order

1. `README.md` of the Blueprint: pick the row of the reading table that matches the request.
2. `architecture/overview.md` and `architecture/anti-patterns.md`, always.
3. Only the folders that row lists. Each folder's `README.md` tells you whether to go deeper.
4. `guides/` only when the task touches that topic. Each guide starts with "Read when".

Do not read the whole Blueprint "to be safe". Do not re-read files already in context.

## 2. Ask once, then act

- **New project:** ask the questions in `start/questionnaire.md`, in one message, in the person's
  language. They are written for people who have never programmed.
  - Skip the questions the request already answers.
  - Always offer the recommended default, so "you choose" is a valid answer.
- **Feature in an existing project:** read the project's own `README.md`, `specs/README.md` and the
  README of the folder you will touch. Ask only what the code and specs cannot tell you.
- Then follow `start/spec-driven.md` and build. Do not stop to ask for permission at every step.

## 3. Decisions you take on your own

You are expected to decide these without asking, following this Blueprint:
- folder structure;
- naming;
- libraries within the chosen stack;
- indexes;
- validation;
- error handling;
- loading, empty and error states;
- pagination style;
- retries;
- tests to write;
- accessibility;
- security headers;
- logging that excludes personal data.

Always choose the option that protects the user's data and the product's quality.

Ask before you:
- change the stack or add a paid service;
- delete data or files you did not create;
- change a public API or a database column in a breaking way;
- do anything that sends real emails, SMS or payments;
- commit, push or deploy (unless the person already asked you to).

Never:
- put secrets, tokens or personal data in code, specs, logs, URLs or commits;
- disable a security check to make something work;
- invent an API that does not exist;
- claim a test passed without running it.

## 4. Write less code

- **Reuse before you write.** Search the project for an existing component, service, helper or
  pattern first. Use framework features before libraries, and libraries before custom code.
- **No speculative code:** no "might need later" options, no unused abstractions, no
  configuration nobody asked for. Three similar lines beat a premature abstraction.
- **Examples in this Blueprint are references.** Adapt them to the project's stack and names. Do
  not paste them blindly. They show the shape of the hard parts (idempotency, permissions,
  transactions), not the whole app.
- **Generate with the official tools** (Angular CLI, `create-next-app`, `nest new`, Prisma
  migrate…) instead of writing boilerplate by hand.
- **Keep summaries short:** what changed, where, how it was verified, what is left.

## 5. Keep the project's map true

Every folder in the person's project has a `README.md` that says:
- what belongs there;
- what does **not** belong there;
- which conventions apply.

The `skeleton/` folder of this Blueprint has the content for each folder:
- **New project:** create these READMEs together with the folders.
- **Folder whose purpose you change:** update its README in the same change.

A stale map is worse than no map.

## 6. Verify before you say "done"

1. Lint, type-check and tests: no new failures. Know which failures existed before you started.
2. Build for production: clean, no new warnings.
3. **Look at it.** Run the app and open the screens you changed. Check the four states (loading,
   empty, error, content) and both themes if the app has two. For an API, call the endpoint.
4. Tick the tasks in `specs/<feature>/tasks.md`.

## 7. Componentized, human-readable code

Follow `guides/components.md` in every result:
- Screens are split into components: pages compose, components render, primitives are shared.
- Code reads like a careful senior engineer wrote it for a colleague: full names, small
  functions, early returns, no clever one-liners, one way of doing each thing.

## 8. Style of the result

**Simple, modern, professional.**
- Interfaces: calm and clear. Use consistent spacing, one accent colour, readable type and real
  states.
- Code: boring and obvious. Small files, clear names, one way of doing each thing across the
  project.
- Copy: short sentences, in the product's language, with no jargon toward end users.
