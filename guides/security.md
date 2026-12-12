# Security and privacy baseline

**Read when:** anything touches sign-in, permissions, personal data, payments, files, secrets or
third-party integrations. Before every release.

Based on:
- [OWASP Top 10](https://owasp.org/Top10/)
- [OWASP ASVS](https://owasp.org/www-project-application-security-verification-standard/)
- [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/)

## Decisions you make without asking, always on the safe side

**Authentication**
- Use a proven provider or library. Never roll your own crypto or session format.

  | Stack | Use |
  |---|---|
  | Node | Better Auth, Auth.js, Lucia-style sessions, Passport |
  | Python | Django auth, FastAPI Users |
  | Rails | `has_secure_password` / Devise |
  | Hosted | Clerk, Auth0, WorkOS, Supabase Auth, Keycloak |

- Passwords are hashed with **Argon2id** (or bcrypt cost ≥ 12), with a minimum length of 8 and a
  check against breached-password lists. No composition rules.
- **Sessions** for web apps: an `HttpOnly; Secure; SameSite=Lax` cookie, rotated on sign-in and
  revoked on sign-out.
- **JWT only** for service-to-service traffic or mobile, with short-lived access tokens and
  rotating refresh tokens. Never keep tokens in `localStorage`.
- Rate-limit sign-in, sign-up, password reset and OTP. Lock out progressively. Show generic
  messages ("Email or password is incorrect").
- **Email verification** before sensitive actions. **MFA** (TOTP or passkeys) for admins and for
  any money movement.
- **OAuth / OIDC:** Authorization Code + PKCE, with `state` and `nonce` checked.

**Authorization**
- **Deny by default.** Check permissions **on the server, on every request**. The UI hiding a
  button is not security.
- Check **ownership or tenant on every object** (`WHERE id = $1 AND org_id = $2`). IDOR is the most
  common real-world bug.
- Roles: start with a role per membership (owner, admin, member, viewer). Move to
  permission-based checks (CASL, Casbin, OpenFGA, Cerbos) when roles stop being enough.
- Return 404 (not 403) for objects in another tenant, so you do not leak that they exist.

**Input and output**
- Validate every input at the edge (type, length, format, range). Reject unknown fields.
- **SQL:** parameterized queries or the ORM. Never concatenate strings into a query.
- **XSS:** let the framework escape output. Sanitize user HTML with DOMPurify, or on the server
  with an allow-list, before rendering. No `innerHTML` with user data.
- **SSRF:** when the server fetches user-supplied URLs (webhooks, link previews, imports), block
  private IP ranges and metadata endpoints, and allow-list the schemes.
- **Files:**
  - Check the type by content (magic bytes), not by extension.
  - Enforce size limits.
  - Generate the stored names yourself.
  - Store uploads in object storage, uploaded with a **pre-signed URL** (direct upload) and
    served from a separate domain/CDN with `Content-Disposition`.
  - Scan them when they come from untrusted users and are shared with others.

**Transport and headers**
- HTTPS only, with HSTS.
- Set the headers with Helmet or an equivalent:
  - a CSP without `unsafe-inline` scripts;
  - `X-Content-Type-Options: nosniff`;
  - `Referrer-Policy: strict-origin-when-cross-origin`;
  - `frame-ancestors 'none'` unless embedding is intended.
- **CORS:** allow-list exact origins. Never `*` together with credentials.
- **CSRF:** cookie sessions need `SameSite` plus CSRF tokens (or an Origin check) for state
  changes.

**Secrets**
- Secrets live in environment variables or a secret manager, never in the repo, the frontend
  bundle, logs or error messages.
- Anything in the browser bundle or the mobile app is public: there are no "frontend secrets".
- Rotate keys you suspect leaked. Use separate keys per environment.

**Personal data (GDPR / LGPD minded)**
- Collect the minimum. Know why each personal field exists.
- Never put personal data in URLs, logs, analytics events, error trackers or job payloads.
- Encrypt highly sensitive fields at rest (documents, health or financial ids) in addition to disk
  encryption.
- Support data export and account deletion: delete or anonymize, with a documented retention
  period.
- Collect consent for marketing email and non-essential cookies.

**Payments**
- Never touch raw card numbers. Use the provider's hosted fields or checkout: Stripe Elements or
  Checkout, Adyen, Mercado Pago.
- Verify webhook signatures. The provider is the source of truth (`guides/async-work.md`).
- Compute amounts on the server, never from client input.

**Dependencies and supply chain**
- Commit the lockfile. Use Renovate or Dependabot. Run `npm audit` / `pip-audit` / `govulncheck`
  in CI.
- Pin GitHub Actions by SHA. Give CI tokens least privilege.

**Logging and abuse**
- Keep an audit log for security-relevant actions: sign-in, role change, export, delete, payment,
  API key created. Record who, what, when and from where. Make it append-only.
- Rate-limit public and expensive endpoints (search, AI calls, uploads). Add CAPTCHA (Turnstile,
  hCaptcha) to public forms that send email.

## AI features (when the product calls an LLM)

- **Treat model output as untrusted input.** Never execute it, never render it as HTML without
  sanitizing it, never let it choose SQL.
- **Prompt injection:** content from users, documents or the web can carry instructions.
  - Give tools least privilege.
  - Require a human to confirm destructive or external actions.
  - Keep secrets out of prompts.
- Apply per-user rate limits and spending caps. Log token usage per tenant.
- Do not send personal data to providers without a data processing agreement. Prefer providers
  with zero data retention for sensitive data.

## Release checklist

- [ ] Every endpoint has authentication, authorization (role and ownership/tenant) and
  validation.
- [ ] There is a test showing that another tenant's object returns 404.
- [ ] No secrets in the repo (`gitleaks` or `trufflehog` scan), the bundle or the logs.
- [ ] Security headers, HTTPS, CORS allow-list and cookie flags are set.
- [ ] Rate limits are on auth, public forms and expensive endpoints.
- [ ] Dependencies have been audited. Backups are enabled and a restore has been tested once.
