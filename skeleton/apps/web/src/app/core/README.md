# core/

App-wide singletons:
- `api/`: `ApiClient` (base URL, credentials, Problem Details mapped to `AppError`, 401 →
  sign-in);
- `session/`: `SessionStore` (signals), `authGuard`;
- `realtime/` (if the product has live updates): one connection, typed events;
- `theme/`, `config/`.

**Does not belong here:** screens or feature-specific services.
