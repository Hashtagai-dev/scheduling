# api/

**Read when:** adding or changing an endpoint.

- `endpoints.md`: the REST API, who may call each route, and the error codes the UI handles.

Conventions are in `guides/backend.md`:
- the `/api/v1` prefix;
- Problem Details errors with a stable `code`;
- cursor pagination;
- `Idempotency-Key` on creating `POST`s;
- an OpenAPI document generated from the code.
