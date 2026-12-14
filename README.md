# kita — Keith's Information Technology Architecture

The distribution unit for the kita fleet: **19 small, composable,
production-proven modules** for building micro-SaaS products. Each module does
one job. This repo contains no product code and duplicates none — it catalogs
the modules, pins their versions, and gives build agents everything needed to
compose them.

## Philosophy

- **Small parts, loosely joined.** Every module is independently adoptable.
  Take what the product needs; leave the rest.
- **Production-proven, not greenfield.** Each module was extracted from a
  system that actually ran — incidents included, lessons encoded.
- **One buyer, one channel.** The product thesis these modules serve: find one
  buyer, one acquisition channel, and a verdict — not vibes.

## The 19 modules

| Module | What it is | Reach for it when… |
|---|---|---|
| [kita-web](https://github.com/cunicopia-dev/kita-web) | Nuxt 4 + Nuxt UI single-artifact web tier: one build produces the prerendered marketing site and the authenticated SPA, with layouts, route gating and dry-runnable deploys. | The product needs a website + logged-in app from one codebase. |
| [kita-api](https://github.com/cunicopia-dev/kita-api) | The shared API design contract: OpenAPI template plus conventions for routes, envelopes, errors, pagination, auth, versioning. | Before writing any backend endpoint — keeps every service speaking one dialect. |
| [kita-auth](https://github.com/cunicopia-dev/kita-auth) | Auth building blocks: Firebase client auth, AWS Lambda API Gateway authorizer, Postgres user store. Guest-by-default, three credential types. | The product needs login, API keys, or tiered access. |
| [kita-db](https://github.com/cunicopia-dev/kita-db) | Postgres data layer: a 3-table core (users, API keys, app settings) plus 12 opt-in packs, all idempotent and proven by `scripts/verify.sh`. | You need a system of record. Apply core, add packs only as needed. |
| [kita-stripe](https://github.com/cunicopia-dev/kita-stripe) | Stripe payments: Payment Links first, an idempotent signature-verified webhook, subscription state in Postgres, then Checkout and Customer Portal. | The product takes money. |
| [kita-email](https://github.com/cunicopia-dev/kita-email) | Transactional email: idempotent send with a sent-log, SES by default, bounce/complaint suppression, dev never sends. | The product sends receipts, magic links or alerts. |
| [kita-search](https://github.com/cunicopia-dev/kita-search) | Triple hybrid search in Postgres: keyword + trigram + semantic (local CPU embeddings via Ollama), fused with weighted RRF. | The product needs search, dedupe or "find similar". |
| [kita-mobile](https://github.com/cunicopia-dev/kita-mobile) | Capacitor iOS/Android wrapper turning a kita-web Nuxt app into native App Store and Play Store binaries. | The product needs native mobile presence. Requires kita-web beside it. |
| [kita-mcp-server](https://github.com/cunicopia-dev/kita-mcp-server) | Generic FastMCP resource server over any REST backend on streamable HTTP: give it a base URL, agents get tools. | The product should be usable by AI agents — the agent economy is a buyer too. |
| [kita-agentcore](https://github.com/cunicopia-dev/kita-agentcore) | Hosted multi-server agent layer: parameterized CloudFormation stacks deploying FastMCP servers on Bedrock AgentCore, plus a Firebase-backed OAuth server. | The product's MCP surface needs public hosting with real OAuth. |
| [kita-infra](https://github.com/cunicopia-dev/kita-infra) | AWS platform patterns: 3-tier VPC, bastion, ECR, phased deploys, S3+CloudFront static hosting, RDS tunnels and backups, cron skeletons, agent dispatcher. | The product is ready for real AWS hosting. |
| [kita-py-client](https://github.com/cunicopia-dev/kita-py-client) | `restkit`: typed Python client for kita-api-shaped REST APIs; CSV endpoints become typed tables. One dependency (httpx). | Agents or data jobs need to talk to the product's API from Python. |
| [kita-seo-engine](https://github.com/cunicopia-dev/kita-seo-engine) | Programmatic SEO machine (battle-tested on ~53k pages): nightly entity-page rebuilds plus direct-HTML long-tail generation, gated sitemaps, IndexNow. | The growth motion is search. |
| [kita-brand](https://github.com/cunicopia-dev/kita-brand) | Headless-browser brand asset and document pipeline: HTML templates → Playwright → PNG/MP4/PDF. Zero config. | The product needs marketing assets, repeatable visual content, or generated PDFs (reports, rosters, invoices), no designer. |
| [kita-twitter-bot](https://github.com/cunicopia-dev/kita-twitter-bot) | Generic scheduled social-poster framework: deterministic captions + card images from cron rules, dry-run safe. | The product needs an always-on social presence. |
| [kita-affiliate](https://github.com/cunicopia-dev/kita-affiliate) | Full affiliate/partner lifecycle: application, approval, cookie-free click tracking, lifetime attribution, commission states. | The growth motion is partners. |
| [kita-batch](https://github.com/cunicopia-dev/kita-batch) | Batch/job framework: one idempotent Job shape for every scheduled worker, Lambda or plain cron. | Any recurring data work — pollers, ETL, nightly rebuilds. |
| [kita-lakehouse](https://github.com/cunicopia-dev/kita-lakehouse) | Small-scale data-warehouse pattern library: raw → model → serve, stage-then-merge loads, entity universes, refresh cadences. | The product outgrows "just Postgres tables" and needs an analytics layer. |
| [kita-digest](https://github.com/cunicopia-dev/kita-digest) | Scheduled email digest pipeline: collect → generate → render once → batched SES fan-out, per-recipient personalization. | The product needs recurring user emails (daily ledgers, alert digests). |

## What runs, and what you copy

Two kinds of module live here.

- **Tested code**, with tests that run in CI on every push: kita-email,
  kita-search, kita-stripe, kita-digest, kita-affiliate, kita-auth and
  kita-brand. Tests that need Postgres or Ollama skip without them.
- **Patterns and templates** you copy and adapt: kita-api, kita-lakehouse,
  kita-infra, kita-mobile, kita-seo-engine, kita-web, kita-db and
  kita-agentcore. kita-batch, kita-twitter-bot, kita-mcp-server and
  kita-py-client ship a runnable example instead of a test suite.

## How the modules relate

Hard dependencies are rare by design. The ones that matter:

- **kita-mobile → kita-web.** The mobile wrapper orchestrates builds of the
  Nuxt app beside it (`KITA_WEB_DIR`).
- **kita-py-client / kita-mcp-server → kita-api.** Built to consume
  kita-api-shaped backends.
- **kita-auth implements kita-api's auth contract.** The OpenAPI template
  names the shapes; the Lambda authorizer enforces them.

Schema overlaps to reconcile when composing:

- Users and API keys: **kita-db core** wins; skip kita-auth's `sql/user-schema.sql`.
- Affiliates: if you run kita-affiliate's service, its `schema.sql` wins; skip
  kita-db's affiliates pack.
- Billing lives in kita-stripe, email send/suppression in kita-email.

## For humans: adopting modules

Each module README is the adoption guide: copy its templates, rename the
`{{PLACEHOLDERS}}`, prune what you don't need. Modules are adopted into your
product repo — never forked per product, never edited in place. Improvements
that generalize go back upstream to the module repo.

## For agents: the fast path

1. Read [AGENTS.md](AGENTS.md) — the full build-agent briefing.
2. Read [kita.json](kita.json) — the machine-readable manifest: repo URLs,
   pinned SHAs, dependency hints.
3. Run the scaffolder:

```bash
./scaffold.sh --list                       # show all 19 modules
./scaffold.sh my-app kita-web kita-db kita-auth
```

This clones the chosen modules at their manifest-pinned SHAs into `my-app/`
and prints next steps. Your first command on a fresh build is:

```bash
git clone https://github.com/cunicopia-dev/kita && cd kita && ./scaffold.sh --list
```

## License

Apache-2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
If you build on kita, keep the NOTICE with your copy.
