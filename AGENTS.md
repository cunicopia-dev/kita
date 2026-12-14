# AGENTS.md — build-agent briefing for the kita fleet

You are building a micro-SaaS product on **kita** (Keith's Information
Technology Architecture): 19 small, composable modules.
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
- **Reconcile overlapping schemas.** kita-db core is the source of truth for
  users and API keys: do not also apply kita-auth's `sql/user-schema.sql`.
  kita-db is a 3-table core plus opt-in packs; apply only the packs the
  product needs. Billing tables belong to kita-stripe and email send/suppression
  tables to kita-email, not kita-db. Affiliates are the exception: if you run
  kita-affiliate's service, apply its `schema.sql` and skip kita-db's
  affiliates pack.
- **`.env.example` is shapes, never secrets.** Every module documents its env
  vars this way. Keep it that way in your product.
- **Respect the human gates.** Store uploads (kita-mobile release scripts),
  production deploys, and billing-adjacent actions stop for human approval by
  design. Do not automate around them.
- **Validate infra before deploying.** Run kita-infra's `scripts/validate.sh`
  (cfn-lint, and `--aws` for `validate-template`) before any stack deploy.
  kita-email's CloudFormation template has not been validated against AWS yet.
- **Report gaps, don't paper over them.** If a module's README is thin, a
  template doesn't cover your case, or two modules conflict, say so in your
  report. The fleet improves on incident reports.

## Module picker cheat sheet

| Product need | Modules |
|---|---|
| Marketing site + logged-in app | kita-web |
| Backend endpoints | kita-api (contract) + your runtime of choice |
| Login, API keys, tiers | kita-auth (+ kita-db for the user tables) |
| Postgres schema | kita-db (core, plus only the packs you need) |
| Take payments | kita-stripe (start with a Payment Link) |
| Transactional email (receipts, magic links, alerts) | kita-email |
| Search, dedupe, "find similar" | kita-search |
| iOS/Android apps | kita-mobile (requires kita-web) |
| Let AI agents use the product | kita-mcp-server, then kita-agentcore for hosted |
| AWS hosting | kita-infra |
| Python access to the API | kita-py-client |
| Search-driven growth | kita-seo-engine |
| Brand assets / social images | kita-brand |
| PDFs and documents (reports, rosters, invoices) | kita-brand |
| Automated social posting | kita-twitter-bot |
| Partner/referral program | kita-affiliate |
| Cron jobs / ETL / pollers | kita-batch |
| Analytics warehouse | kita-lakehouse |
| Recurring emails | kita-digest |

## Conventions you'll see in every module

- Apache-2.0 with a NOTICE file. Modules are adopted into your repo, not
  installed as packages, so keep each module's NOTICE with the copy.
- `{{PLACEHOLDER}}` tokens in template files — rename on adoption.
- `docs/` holds incident-driven knowledge: gotchas, checklists, pattern
  catalogs. Read them before improvising; every rule was paid for.
- Sibling-module cross-links in READMEs — follow them to find the other half
  of a pattern.
