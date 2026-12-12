# data/

**Read when:** creating the database, a migration or a query.

- `model.md`: entities, relationships and the rules on them.
- `schema.sql`: PostgreSQL 16 DDL with indexes and constraints. It was applied to a real
  PostgreSQL 16 to check it. Translate it to your migration tool (Prisma, Drizzle, Django,
  Rails, Laravel…) without changing the rules.
