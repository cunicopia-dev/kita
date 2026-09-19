# AGENTS.md — build-agent briefing for the kita fleet

You are building a micro-SaaS product on **kita** (Keith's Information
Technology Architecture): 16 small, composable, production-proven modules.
Each module does one job. Your product composes them; it does not reimplement
them.

## The golden path

1. **Read the product spec** you were given (buyer, channel, what it does).
2. **Read `kita.json`** in this repo — the manifest. Every module has a repo
   URL, a pinned SHA (the version this fleet was validated against), a
   one-liner, dependency hints, and notes.
3. **Pick modules** for the spec. Defaults for a standard SaaS:
   `kita-web` (frontend) + `kita-api` (contract) + `kita-auth` (login) +
   `kita-db` (data). Add `kita-mobile` for native apps, `kita-mcp-server` for
   agent access, `kita-seo-engine` for search growth, `kita-batch` for
   scheduled work, `kita-infra` for AWS hosting. The rest are situational —
   read their one-liners before reaching.
4. **Scaffold:** `./scaffold.sh <app-name> <module...>` clones your picks at
   their pinned SHAs into `<app-name>/` and prints next steps.
5. **Adopt each module per its README.** The universal pattern: copy the
   `*.template.*` files, rename the `{{PLACEHOLDERS}}` (app name, URLs, IDs),
   prune what the product doesn't need, wire modules together in your product
   repo.

## Laws

- **Never fork a module per product.** Adopt its templates into your product
  repo. Improvements that generalize go back upstream to the module repo as a
  separate change — not silently bundled into your product.
- **Never edit a module in place** to fit your product. If the template can't
  express what you need, that's a gap to report upstream, not a reason to
  diverge.
- **Reconcile overlapping schemas.** kita-db is the schema source of truth:
  it already contains users/API keys (`migrations/03_users.sql`) and
  affiliates (`migrations/09_affiliates.sql`). Do not also apply
  kita-auth's `sql/user-schema.sql` or kita-affiliate's `schema.sql` on top
  of it — pick one.
- **`.env.example` is shapes, never secrets.** Every module documents its env
  vars this way. Keep it that way in your product.
- **Respect the human gates.** Store uploads (kita-mobile release scripts),
  production deploys, and billing-adjacent actions stop for human approval by
  design. Do not automate around them.
- **Validate infra on first deploy.** kita-infra's CloudFormation templates
  were never `validate-template`d — run
  `aws cloudformation validate-template` before deploying any of them.
- **Report gaps, don't paper over them.** If a module's README is thin, a
  template doesn't cover your case, or two modules conflict, say so in your
  report. The fleet improves on incident reports.

## Module picker cheat sheet

| Product need | Modules |
|---|---|
| Marketing site + logged-in app | kita-web |
| Backend endpoints | kita-api (contract) + your runtime of choice |
| Login, API keys, tiers | kita-auth (+ kita-db for the user tables) |
| Postgres schema | kita-db |
| iOS/Android apps | kita-mobile (requires kita-web) |
| Let AI agents use the product | kita-mcp-server, then kita-agentcore for hosted |
| AWS hosting | kita-infra |
| Python access to the API | kita-py-client |
| Search-driven growth | kita-seo-engine |
| Brand assets / social images | kita-brand |
| Automated social posting | kita-twitter-bot |
| Partner/referral program | kita-affiliate |
| Cron jobs / ETL / pollers | kita-batch |
| Analytics warehouse | kita-lakehouse |
| Recurring emails | kita-digest |

## Conventions you'll see in every module

- `private: true`, `UNLICENSED`, no CI workflows — these are adopted, not
  published.
- `{{PLACEHOLDER}}` tokens in template files — rename on adoption.
- `docs/` holds incident-driven knowledge: gotchas, checklists, pattern
  catalogs. Read them before improvising; every rule was paid for.
- Sibling-module cross-links in READMEs — follow them to find the other half
  of a pattern.
