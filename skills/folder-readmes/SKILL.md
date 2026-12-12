---
name: folder-readmes
description: Create or update the README.md of each project folder (what belongs there, what does not, conventions, example) when scaffolding a project or when a folder's purpose changes.
---

# Keep a README in every folder

1. Find the matching file in the Blueprint's `skeleton/`. Its path mirrors the project's
   (`skeleton/apps/web/src/app/core/README.md` → `apps/web/src/app/core/README.md`).
   `skeleton/README.md` explains the tree. `skeleton/PROJECT_README.md` becomes the project's root
   `README.md`.
2. Copy it, then adapt it to this project: real names, the chosen stack, and the files that exist.
3. Each README has 5 to 30 lines:
   - one sentence on the folder's job;
   - **Belongs here** and **Does not belong here** (say where it goes instead);
   - conventions (naming, patterns);
   - an example file to copy, when one exists.
4. When you add, move or rename a folder in the same change, update the parent README too, if it
   lists its children.
5. Never leave a README describing files that no longer exist. A stale map is worse than no map.
