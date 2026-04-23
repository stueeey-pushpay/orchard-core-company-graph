---
description: Research on Lombiq — the Hungarian consultancy that serves as Orchard Core's de-facto commercial anchor — and the ecosystem economics surrounding the project
tags: [research, organisation, lombiq, ecosystem, economics, orchardcore]
audience: { human: 40, agent: 60 }
purpose: { research: 85, reference: 15 }
---

# Lombiq and Ecosystem Economics

Research for readers who need to understand **the commercial organisation whose existence sustains Orchard Core**, and the economics of a project that has no first-party company behind it. Lombiq is not officially the steward; structurally, it functions as one.

## Context

Most CMS projects at Orchard Core's scale have a primary commercial entity attached — Umbraco HQ for Umbraco, Kentico Software for Kentico, Progress for Sitefinity, Automattic for WordPress. Orchard Core does not. The project lives inside the .NET Foundation with no corporate parent.

The economic gap is filled informally by Lombiq, a Hungarian consultancy that has made Orchard Core the centre of its business. Lombiq operates the community's de-facto SaaS platform (DotNest), publishes the main community content hub (OrchardDojo), contributes substantial engineering time under its own handles and via employees, runs conference infrastructure for Orchard Harvest, and stewards satellite projects including OrchardCore.Commerce.

The result is an ecosystem that functions but has unusual concentration: one consultancy's commercial success is load-bearing for the project's commercial viability.

---

## The company

Lombiq Technologies Ltd. is headquartered in Budapest, Hungary. Founded by Zoltán Lehóczky (GitHub: [Piedone](https://github.com/Piedone)) who remains CEO. Company size is not publicly disclosed; headcount is not stated on its site.

Lombiq's self-description on its Orchard Core development page: *"get your Orchard Core-based project done by those who are part of the core contributor team of Orchard Core."* [🔗 lombiq.com/orchard-core-development](https://lombiq.com/orchard-core-development)

Named clients (from Lombiq's site and case studies): **Live Nation, Smithsonian, Microsoft, .NET Foundation**. The Smithsonian engagement is the most commercially credible of the four — a US federal institution running an Orchard Core-based deployment through Lombiq. Microsoft and .NET Foundation engagements are plausible given Lombiq's ecosystem role but the exact scope of each is not detailed publicly.

> 📚 Source: [Lombiq — Orchard Core Development](https://lombiq.com/orchard-core-development).

## Products

### DotNest — Orchard Core as a SaaS

[DotNest](https://dotnest.com/) is Lombiq's hosted multi-tenant Orchard Core platform. It is the closest thing the Orchard Core ecosystem has to a first-party SaaS equivalent to Umbraco Cloud or Umbraco Heartcore.

- Self-reported scale: **7,200+ sites** created since 2014 (home-page figure)
- Free tier on `*.dotnest.net` subdomain
- Paid tiers for custom domains and advanced features (specific pricing tiers not surfaced on the public-facing pages examined)
- Pre-installed Lombiq modules including hosting suite, AI modules, ecommerce tools, CDN, Elasticsearch-backed search, caching, email
- Marketed via Microsoft Azure Marketplace

> 📚 [DotNest home page](https://dotnest.com/); [DotNest on Microsoft Marketplace](https://marketplace.microsoft.com/en-us/product/saas/lombiq.dotnest-orchard-cms).

DotNest uses Lombiq's own **Hosting Suite** — a product sold separately to organisations that want to operate multi-tenant Orchard Core at scale themselves. The Hosting Suite is described as running "thousands of tenants" on a single deployment. [🔗 dotnest.com/knowledge-base/topics/lombiq-hosting-suite](https://dotnest.com/knowledge-base/topics/lombiq-hosting-suite)

### Hastlayer

Hastlayer is an unrelated Lombiq product that compiles .NET software into FPGA hardware. Mentioned here only to indicate that Lombiq is not solely an Orchard Core company, and the company has technical depth beyond CMS consulting.

### Orchard Dojo

[OrchardDojo.net](https://orcharddojo.net/) is Lombiq's community content operation. It publishes:

- **Weekly "This Week in Orchard"** digest — covers commits, PRs, releases, community news. A high-cadence signal of community activity.
- Training resources and tutorials
- Migration guides (including the [Orchard 1.x to Orchard Core migration guide](https://orcharddojo.net/blog/how-to-migrate-an-orchard-1-application-to-orchard-core))
- Event coverage for Orchard Harvest

Orchard Dojo is branded separately from Lombiq but is operated and staffed by Lombiq.

## Engineering gravity on Orchard Core proper

Lombiq's commit presence on `OrchardCMS/OrchardCore`:

| Login | Identified as | Lifetime commits | Last-12m commits |
|---|---|---|---|
| `Piedone` | Zoltán Lehóczky (CEO) | 175 | 20 |
| `sarahelsaig` | Sára Saighead | ~150 (estimate, individual handle) | 13 |
| `LombiqBot` | Lombiq automation | ~50 (estimate) | — |

> 📄 Source: `gh api repos/OrchardCMS/OrchardCore/contributors` (lifetime) and `commits?since=...` (12-month) — April 2026.

PR titles from Lombiq employees carry internal issue codes (e.g. `OCORE-262`, `OSOE-925`), indicating Lombiq maintains a dedicated issue tracker for its Orchard Core work. That level of integration points to Orchard Core contribution being part of Lombiq's billable engineering operation, not a side project.

## Stewardship of OrchardCore.Commerce

OrchardCore.Commerce — the commerce module for Orchard Core — is a separate repository under the OrchardCMS organisation but is stewarded almost entirely by Lombiq. Primary-source commit data:

| Login | Commits | Affiliation |
|---|---|---|
| `sarahelsaig` | 327 | Lombiq |
| `DemeSzabolcs` | 182 | Lombiq |
| `bleroy` | 109 | Bertrand Le Roy (originator of Nwazet Commerce, the predecessor; now independent) |
| `agriffard` | 72 | Microsoft MVP, France |
| `LombiqBot` | 57 | Lombiq automation |
| `Psichorex` | 52 | Lombiq |
| `porgabi` | 26 | Lombiq |
| `microposmp` | 26 | Lombiq |

> 📄 Source: `gh api repos/OrchardCMS/OrchardCore.Commerce/contributors` — April 2026.

Of the top eight committers, six are Lombiq employees. The project's stewardship was formally handed to Lombiq in May 2022 when Bertrand Le Roy (the original creator) sought a maintainer. [📚 [GitHub Discussion #120](https://github.com/OrchardCMS/OrchardCore.Commerce/discussions/120)]

Lombiq's own positioning: *"We are the stewards and contribute continuously to Orchard Core Commerce, the ecommerce module for Orchard Core."* [🔗 lombiq.com/open-source](https://lombiq.com/open-source)

Deep detail on the Commerce module itself lives in [`../trends/commerce-content-convergence.md`](../trends/commerce-content-convergence.md).

## Tooling ecosystem under the Lombiq brand

Lombiq publishes open-source tooling that has become de-facto standard for serious Orchard Core development:

- [Lombiq/UI-Testing-Toolbox](https://github.com/Lombiq/UI-Testing-Toolbox) — Selenium-based functional testing with ZAP security scanning integration
- [Lombiq/GitHub-Actions](https://github.com/Lombiq/GitHub-Actions) — reusable CI workflows for Orchard Core projects
- [Lombiq/Orchard-Training-Demo-Module](https://github.com/Lombiq/Orchard-Training-Demo-Module) — the reference learning codebase
- Numerous individual module repos for features that are not part of the core project

This tooling depth is unusual for a project at Orchard Core's size. It both supports the ecosystem and creates a de-facto tooling monoculture: teams who adopt the Orchard Core stack at scale typically adopt Lombiq's tooling, practices, and patterns along with it.

## Event infrastructure — Orchard Harvest

Orchard Harvest is the annual Orchard Core conference. Recent editions:

- **Harvest 2024** — Las Vegas
- **Harvest 2025** — Prague (Hotel Botanique, 11–12 November)
- **Harvest 2026** — announced for 2026

The Prague Harvest was organised and ticketed via Tickettailor under "LombiqTechnologiesLtd". [🔗 Harvest 2025 ticket page](https://www.tickettailor.com/events/lombiqtechnologiesltd/1790102) Lombiq is the practical conference organiser, even when the event is presented under the Orchard Core community banner.

## Other commercial contributors

Lombiq is the dominant commercial presence but not the only one. Identifiable non-Lombiq engineering effort:

- **Microsoft** — via Sébastien Ros (employed) and supporting infrastructure (the .NET Blog publishes Orchard Core announcements; Microsoft MVPs contribute)
- **Antoine Griffard (agriffard)** — Microsoft MVP, lifetime #1 committer, independent of Lombiq. [🔗 antoinegriffard.com](https://antoinegriffard.com)
- **Mike Alhayek (MikeAlhayek)** — Las Vegas consultancy; runs **CrestApps**, the separate company that ships the AI module suite for Orchard Core. [🔗 crestapps.com](https://crestapps.com)
- **Hisham Bin Ateya (hishamco)** — Yemen, independent; one of the top-three recent-year committers
- **Georg von Kries (gvkries)** — Torsten Leithold & Georg von Kries GbR, Hannover; top recent human committer
- **Mayne, Marcussen, Savard, Kéchichian** — smaller consultancies or freelance, distributed across Europe/NZ/North America

## The concentration picture

```
┌────────────────────────────────────────────────────────────────┐
│                   Orchard Core (the project)                   │
│                   BSD-3-Clause · .NET Foundation                │
└────────────────────────────────────────────────────────────────┘
          │                        │                       │
          ▼                        ▼                       ▼
   ┌──────────────┐       ┌──────────────────┐     ┌─────────────────┐
   │  Lombiq (HU) │       │  Microsoft (US)  │     │  Individuals    │
   │  (dominant)  │       │                  │     │  + micro-consul-│
   └──────────────┘       └──────────────────┘     │  tancies        │
          │                        │                └─────────────────┘
          │                        │
    ┌─────┴─────┬────────┬─────┐   │
    ▼           ▼        ▼     ▼   ▼
 DotNest    Hosting   OC Dojo  Harvest  Sébastien Ros
 (SaaS)     Suite     (docs)   (event)  (BDFL, YesSql,
                                         Fluid, Jint)

 OrchardCore.Commerce stewardship: Lombiq
 Tooling ecosystem: Lombiq
 Weekly community content: Lombiq
 Main commercial consultancy: Lombiq
```

The diagram makes the structural point: multiple ecosystem functions that would usually be split across independent entities are consolidated inside Lombiq. Microsoft's role is narrower — a single engineer's architectural authority, plus distribution and marketing reach via the .NET Blog.

## Economic flows

| Flow | Source | Destination |
|---|---|---|
| Engineering time on Orchard Core | Lombiq payroll; Microsoft salary; independent contractor time | OrchardCMS/OrchardCore repository |
| Hosting revenue | DotNest customers | Lombiq |
| Consulting revenue | Project clients (Smithsonian, Live Nation, others) | Lombiq |
| Commerce module development | Lombiq payroll; Bertrand Le Roy's originator contributions | OrchardCMS/OrchardCore.Commerce |
| Event revenue | Harvest ticket sales | Lombiq (operator) |
| Training revenue | Orchard Dojo / Lombiq courses | Lombiq |
| No flows identified | No foundation grants; no GitHub Sponsors pool for the core project; no commercial licensing of OC itself | — |

The project itself receives no direct monetary funding. All economic support is routed through contributor employers, principally Lombiq and Microsoft.

## Comparison — what this looks like versus peers

| | Orchard Core | Umbraco | Kentico |
|---|---|---|---|
| Primary commercial entity | **None** (project has no company) | Umbraco HQ (Denmark, private; Monterro majority PE since 2021, Bonnier Capital minority co-invest Sept 2025; ~140 staff) | Kentico Software (CZ, private, ~219 staff) |
| Dominant consultancy | Lombiq (third-party) | Umbraco Gold Partners (many) | Kentico Gold Partners (many) |
| First-party SaaS | **None** (DotNest is third-party) | Umbraco Cloud, Umbraco Heartcore | Kentico SaaS |
| Commercial roadmap authority | **Distributed** | Umbraco HQ product team | Kentico product team |
| Bus factor against parent | n/a | Acceptable (100+ employees) | Acceptable (200+ employees) |
| Concentration risk | **Single consultancy** (Lombiq) for much of operational gravity | Spread across HQ + partner network | Spread across Kentico + partner network |

> 📚 Umbraco employee count (140 by end of 2024): [Umbraco Open Books](https://umbraco.com/about-us/open-books/). Umbraco ownership: [Monterro acquires majority stake in Umbraco (2021)](https://umbraco.com/blog/swedish-software-growth-investor-monterro-acquires-a-majority-stake-in-umbraco/) and [Bonnier Capital minority co-invest (Sept 2025)](https://www.bonnier.com/en/news/bonnier-capital-invests-in-umbraco-to-support-global-growth/). Kentico size: [Craft.co — Kentico](https://craft.co/kentico).

## The honest risk framing

The concentration of ecosystem functions inside one consultancy is observable. Whether that represents a risk depends on assumptions a reader brings:

- If you believe Lombiq's commercial interests are permanently aligned with Orchard Core's, concentration is an asset — a single accountable organisation that ships the work.
- If you believe commercial interests can diverge (acquisition, leadership change, PE intervention, pivot to another technology), concentration is a risk.
- If you're weighing continuity for a long-lived deployment, the relevant observation is that no public statement of succession planning for Lombiq's Orchard Core role has been found. Whether that absence is material depends on the deployment's timeline and risk tolerance.

## Gaps

- **Lombiq's revenue, headcount, and financials** — not publicly disclosed. Estimation would require Hungarian corporate filings or outreach.
- **What share of Lombiq's business is Orchard Core** — not stated; they also operate Hastlayer (FPGA compilation) and other products.
- **DotNest pricing tiers and customer count** — the home page claims 7,200+ sites created since 2014 but does not break that down by active / paid / free tier.
- **Financial flows from Microsoft** — whether Microsoft still funds full-time Orchard Core work or whether Ros's contributions are now more marginal to his Microsoft role. See [`governance-and-stewardship.md`](./governance-and-stewardship.md).
- **Americaneagle.com's actual commercial relationship** — the .NET Foundation page names them as maintainer but no Lombiq-comparable engineering presence is visible in the commit log.
- **Succession planning** — no public documentation of what happens if Lombiq exits or changes direction.

## Source incentives

| Source | Incentive | How to read |
|---|---|---|
| Lombiq company pages | Direct marketing | Accurate on what they do and sell; framing favourable |
| DotNest pages | Direct marketing | Accurate on features; numbers ("7,200+ sites") are self-reported |
| Orchard Dojo blog | Lombiq-operated community content | Useful for event news and release tracking; not neutral on Lombiq's role |
| Open Collective (OrchardCoreContrib) | Community-operated; transparent donations | Trustworthy for what's there, which is modest |
| GitHub API (commits, contributors, PRs) | No agenda | Primary source |
| Third-party ecosystem comparisons | Sometimes partner or MVP authored | Verify claims against primary sources |

---

## Related

- [`governance-and-stewardship.md`](./governance-and-stewardship.md) — decision authority and release process
- [`adoption-and-vitality.md`](./adoption-and-vitality.md) — the community size that Lombiq's commercial viability depends on
- [`../trends/commerce-content-convergence.md`](../trends/commerce-content-convergence.md) — OrchardCore.Commerce under Lombiq stewardship
- [`../competitive/orchard-vs-umbraco.md`](../competitive/orchard-vs-umbraco.md) — the commercial-entity comparison with Umbraco HQ
