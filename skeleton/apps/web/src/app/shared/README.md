# shared/

Feature-agnostic building blocks:
- `ui/`: primitives;
- `utils/`: pure functions (`cn()`, formatting);
- `pipes/`, `directives/`.

**Rule:** nothing here imports `features/` or calls the API.
