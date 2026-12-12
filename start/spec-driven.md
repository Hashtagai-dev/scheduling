# Spec-driven development: specs before code

The person asking may never have heard of a spec. **You take the initiative.** Before you write
code for anything bigger than a small fix, write a short spec and a task list. Then build from them.
Writing the spec takes a few minutes and costs fewer tokens than rewriting code that solved the
wrong problem.

Based on [github/spec-kit](https://github.com/github/spec-kit) (`spec-template.md`,
`plan-template.md`, `tasks-template.md`) and the requirements → design → tasks flow of
[Kiro specs](https://kiro.dev/docs/specs/). Trimmed to what pays off for one agent in one repository.

## When to write a spec

| Request | Spec? |
|---|---|
| New project from this Blueprint | Yes: `specs/000-foundation/`, then one spec per feature |
| New feature, new screen, new module, new integration (payments, email, queues) | Yes |
| Change to how data is stored, or to a public API | Yes, even if small |
| Bug fix, copy change, style tweak, a rename | No: fix it and mention the change in your summary |
| The person says "just do it" or "no spec" | No, but still read `architecture/` first |

## Where specs live (in the person's project)

```
specs/
├── README.md                       index: one line per spec, with its status
├── 000-foundation/                 the first one: stack, structure, conventions
│   ├── spec.md
│   ├── plan.md
│   └── tasks.md
└── 001-<feature-name>/
    ├── spec.md                     WHAT and WHY: no technology in here
    ├── plan.md                     HOW: stack, modules, data, endpoints, screens
    └── tasks.md                    the ordered checklist you work through
```

Number the folders in order (`001-`, `002-`…). The folder name is the feature in kebab-case.

## The flow

1. **Ask.** If `start/questionnaire.md` has not been answered for this project, ask its questions
   first. Do this once per project, not once per feature. Record the answers in
   `specs/000-foundation/spec.md` under "Decisions from the questionnaire".
2. **spec.md.** Write user stories, acceptance scenarios, requirements and edge cases, in the
   person's language and without technical words.
   - Write `[NEEDS CLARIFICATION: …]` wherever you would otherwise guess.
   - At most 3 open questions. Ask them in one message, each with options and your recommended
     default.
3. **plan.md.** Choose the technical approach from this Blueprint: `architecture/`, `data/`,
   `api/`, `backend/`, `frontend/` and `guides/`. List the files you will create or change.
4. **tasks.md.** Write small tasks in dependency order. Group them by user story, so each story
   can ship on its own.
5. **Build.** Do one task at a time. Tick each task (`- [x]`) as it passes its check. Do not
   rewrite the spec silently: if reality differs, update `plan.md` and say so.
6. **Close.** When every task is ticked:
   - Set the spec's status to `Done` in `specs/README.md`.
   - Update the README of every folder you changed (see `guides/code-style.md`).

Small features: one `spec.md` holding all three sections (Spec, Plan, Tasks) is fine. The goal is
clarity, not paperwork.

## spec.md template

```markdown
# <Feature name>

Status: Draft | Approved | In progress | Done
Created: <date>

## Why
<one paragraph: the problem, who has it, what changes when it is solved>

## User stories
### US1: <short title> (P1)
As a <who>, I want <what>, so that <why>.
Acceptance:
1. Given <state>, when <action>, then <result>.
2. Given <state>, when <action>, then <result>.

### US2: <short title> (P2)
…

## Requirements
- FR-001: The system must …
- FR-002: Users must be able to …
- FR-003: … [NEEDS CLARIFICATION: <question>]

## Edge cases
- What happens when <empty / too many / offline / duplicate / no permission / slow network>?

## Out of scope
- <things this feature will not do now>

## Success criteria
- SC-001: <measurable, technology-free: "a new user books a meeting in under 1 minute">
```

Write acceptance scenarios with **Given / When / Then**. For rules that must always hold, use the
EARS patterns that Kiro uses:

- **Always holds:** "The system shall …"
- **Triggered by an event:** "When <trigger>, the system shall …"
- **Holds during a state:** "While <state>, the system shall …"
- **Reaction to a failure:** "If <unwanted condition>, then the system shall …"

## plan.md template

```markdown
# Plan: <Feature name>

## Approach
<3 to 6 sentences: how it works, which Blueprint patterns it follows>

## Stack and constraints
<only what this feature adds or changes; link the foundation plan for the rest>

## Data
<tables and columns added or changed, with indexes and constraints; link data/model.md>

## API
<endpoints added or changed: method, path, request, response, errors>

## Screens
<each screen with its four states: loading, empty, error, content (guides/ui-states.md)>

## Background work
<jobs, queues, schedules, webhooks; or "none" (guides/async-work.md)>

## Security
<who can do what; what data is sensitive; what is logged>

## Files
- create: <path>: <purpose>
- change: <path>: <what changes>

## Risks and decisions
- <decision>: <why, alternatives rejected>
```

## tasks.md template

```markdown
# Tasks: <Feature name>

Format: `- [ ] T001 [P] [US1] <what> (<path>)`
[P] = can be done in parallel (different files, no dependency). [USn] = user story.

## Phase 1: Foundations (blocks everything)
- [ ] T001 <migration / shared type / config> (<path>)

## Phase 2: US1 <title> (P1): the smallest version that delivers value
- [ ] T010 [US1] <test that fails first, when the logic is non-trivial> (<path>)
- [ ] T011 [US1] <implementation> (<path>)
- [ ] T012 [US1] <screen with loading, empty, error and content> (<path>)
Checkpoint: <how to show US1 working>

## Phase 3: US2 <title> (P2)
…

## Final phase: polish
- [ ] T090 Update the README of every folder touched
- [ ] T091 Run lint, tests and build; open the screens and look at them
```

## Rules for you

- **The spec is the contract.** Code that is not traced to a requirement is scope creep. Do not
  write it.
- **Stay technology-free in `spec.md`.** A person who has never coded should understand it.
- **Never invent requirements.** Ask, or write `[NEEDS CLARIFICATION]`.
- **Do not create specs for trivial work.** Do not produce more documents than code.
- **Never paste secrets, personal data or real customer records into a spec.** Specs are
  committed and shared.
- **Once the person approves `spec.md`, keep going.** Do not ask again for each task.
