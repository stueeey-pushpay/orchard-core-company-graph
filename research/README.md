---
description: Research on Orchard Core the organisation, its competitive landscape, and the market trends that shape its context
tags: [research, orchardcore, organisation, competitive, market-trends]
audience: { human: 40, agent: 60 }
purpose: { research: 60, reference: 30, gestalt: 10 }
---

# Orchard Core Research

Material that future readers — human or agent — can reach for when they need more than the code and the docs. Each document presents evidence with sources near claims, flags gaps, and leaves conclusions to the reader.

---

## Axes

| Axis | Question it answers | Folder |
|------|----|----|
| **Organisation** | Who makes Orchard Core. Who funds it. How big is the community. Where it came from. What kind of product it actually is. | [`organisation/`](./organisation/) |
| **Competitive** | What Orchard Core is compared against, and how it fares against the dominant alternative. | [`competitive/`](./competitive/) |
| **Trends** | How the market it sits in is moving — composable DXP, AI in CMS, commerce-content convergence. | [`trends/`](./trends/) |
| **Customer** | What users actually say about Orchard Core in public forums. Raw corpus plus queryable enrichments. | [`customer/`](./customer/) |

The first three are synthesis documents. The fourth is a data corpus with its own structure.

---

## Entry points

| If you want to understand... | Read |
|------|----|
| Who runs the project and who can say yes | [`organisation/governance-and-stewardship.md`](./organisation/governance-and-stewardship.md) |
| The commercial gravity around Orchard Core | [`organisation/lombiq-and-ecosystem-economics.md`](./organisation/lombiq-and-ecosystem-economics.md) |
| How big the community and install base are | [`organisation/adoption-and-vitality.md`](./organisation/adoption-and-vitality.md) |
| The lineage from Orchard 1.x | [`organisation/heritage-orchard-1-to-core.md`](./organisation/heritage-orchard-1-to-core.md) |
| Why "framework or CMS?" is the wrong question | [`organisation/framework-vs-cms-identity.md`](./organisation/framework-vs-cms-identity.md) |
| The .NET CMS peer set | [`competitive/dotnet-cms-landscape.md`](./competitive/dotnet-cms-landscape.md) |
| Orchard Core measured against the dominant OSS .NET CMS | [`competitive/orchard-vs-umbraco.md`](./competitive/orchard-vs-umbraco.md) |
| How the composable DXP category treats Orchard Core | [`trends/composable-dxp-position.md`](./trends/composable-dxp-position.md) |
| AI features in the CMS market and where Orchard sits | [`trends/ai-in-cms.md`](./trends/ai-in-cms.md) |
| Commerce-content convergence and OrchardCore.Commerce | [`trends/commerce-content-convergence.md`](./trends/commerce-content-convergence.md) |

---

## How these documents are written

Each document follows the [effective-markdown research template](help:///skills/effective-markdown/research/template.md) adapted for this knowledge graph:

- **Purpose** declared in the opening — which decision or mental model the document serves
- **Sources near claims** — inline links so a future reader can re-verify without hunting through a references section
- **Evidence hierarchy followed** — primary source (code, GitHub API, official docs) preferred over secondary (blog posts, comparison articles) over tertiary (aggregators, forums) over anecdotal. See [`how-it-works.md`](../how-it-works.md) for the hierarchy
- **Gaps explicit** — what could not be verified is stated, not hidden
- **Source incentives catalogued** — who wrote each source and why matters more than what they wrote
- **No prescription** — "this is what the evidence shows" rather than "you should choose X"

---

## What rots fastest

These documents talk about a moving market. Market-size figures, pricing tiers, release cadence, AI feature availability, and analyst positions drift on a scale of months. Structural claims (governance model, architecture, lineage, category definitions) drift on a scale of years.

When a document is consulted, cross-check time-sensitive claims against primary sources before acting on them. The git history (`git log research/...`) is the authoritative provenance record for when each claim was last re-verified, per the graph's [NoTimestamps](../how-it-works.md) rule.

---

*Research is stewardship. These documents present evidence so someone else can conclude.*
