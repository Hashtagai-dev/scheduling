# shared/ (api)

Cross-cutting infrastructure:
- `db/`;
- `config/`;
- `errors/` (AppError subclasses with stable `code`s, Problem Details filter);
- `guards/`, `decorators/`;
- `jobs/`;
- `logging/`;
- `pagination/`.

**Does not belong here:** business rules.
