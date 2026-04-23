---
description: Cross-cutting themes in public Orchard Core customer feedback — synthesized from raw/ and enriched/signals.csv with every claim traceable to a source_id + URL
tags: [research, customer, themes, orchardcore]
audience: { human: 70, agent: 30 }
purpose: { research: 90, reference: 10 }
---

# Themes

Cross-cutting patterns in the customer feedback corpus. Each theme doc:

- States the shape of the pain in ≤3 sentences.
- Shows the signal volume + severity breakdown.
- Quotes verbatim evidence, each linked to a `source_id` and `source_url` so you can re-open the original post.
- Lists the top feature requests in that area.
- Ends with the DuckDB query that produced its data — replayable against [`../enriched/signals.csv`](../enriched/signals.csv).

## Theme index

| Theme | Pain sources | What it covers |
|---|---:|---|
| [Display & templating](./display-and-templating.md) | 915 | Shapes, placement, Liquid, Razor, templates, themes, alternates |
| [Content modeling](./content-modeling.md) | 779 | Content types, parts, fields, taxonomies, autoroute |
| [Media & assets](./media-and-assets.md) | 381 | Media library, image upload, storage backends (S3, Azure Blob) |
| [Search & indexing](./search-and-indexing.md) | 346 | Lucene, Elasticsearch, index rebuild, query performance |
| [Auth & identity](./auth-and-identity.md) | 338 | OpenId, OAuth, JWT, login flows, external identity providers |
| [Deployment & ops](./deployment-and-ops.md) | 300 | Docker, Azure, IIS, Linux, reverse proxies, load balancers |
| [Headless & GraphQL](./headless-and-graphql.md) | 285 | GraphQL API, REST API, headless CMS use |
| [Workflows](./workflows.md) | 228 | Workflow activities, resumption, correlation, HTTP workflows |
| [Migration & upgrades](./migration-and-upgrades.md) | 227 | 1.x → Core migration, minor-version upgrades, breaking changes |
| [Multi-tenancy](./multi-tenancy.md) | 203 | Tenant isolation, cross-tenant auth, tenant lifecycle |
| [Documentation & learning curve](./documentation-and-learning-curve.md) | 202 | Missing docs, steep curve, magic/abstraction confusion |
| [Competitive landscape](./competitive-landscape.md) | 225 mentions | Who OC is compared to (Umbraco, WordPress, DotNest, DotNetNuke) |

## How to read these docs

- **Quote followed by `— [source_id](source_url)`** — every pain/feature is a real row in [`../enriched/signals.csv`](../enriched/signals.csv), re-openable at the source URL.
- **Counts** — derived from live SQL over signals.csv and were accurate when the doc was generated. Re-run the query at the bottom of each doc to refresh.
- **Synthesis claims** (intro paragraphs) stay close to the data. Where a pattern is inferred across several sources, the inference is grounded in the rows cited below it.
- **Gaps** — each doc ends with what the data does not tell us. Read them.

## Stance

This is voice-of-customer. It is not a priority list, not a roadmap, and not a judgement. The signal is loud where public complaint is loud — GitHub issues and Stack Overflow over-represent developer pain; silent-majority content editors and admins under-represent in this corpus. The [main README](../README.md) catalogues the selection biases in full.

For the raw corpus, start at [`../README.md`](../README.md). For the extracted signals, query [`../enriched/signals.csv`](../enriched/signals.csv) directly.
