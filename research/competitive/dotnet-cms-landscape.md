---
description: Survey of the .NET-ecosystem CMS and content-framework landscape — Umbraco, Kentico, Sitefinity, DNN, Piranha, Squidex, Mixcore, ABP, Cofoundry — with positioning, licensing, adoption signals, and source-incentive notes
tags: [research, competitive, landscape, dotnet, cms, orchardcore]
audience: { human: 40, agent: 60 }
purpose: { research: 85, reference: 15 }
---

# .NET CMS Landscape

Research for readers who need a **peer-set picture** — who Orchard Core is compared against in the .NET CMS space, and how those peers differ in licensing, scale, governance, and architecture. The document is descriptive, not prescriptive.

## Context

Orchard Core competes in a crowded .NET CMS market that spans fully commercial DXP products (Kentico Xperience, Sitefinity), OSS CMSes with commercial ecosystems (Umbraco), single-maintainer OSS projects (Piranha, Squidex), legacy products on older runtimes (DNN), and framework-first products with CMS add-ons (ABP Framework). The peer set shifts depending on whether Orchard Core is evaluated as a CMS or as an application framework; see [`../organisation/framework-vs-cms-identity.md`](../organisation/framework-vs-cms-identity.md).

Each section below captures a single vendor's positioning with sources near claims. A comparison table closes the document. Detailed head-to-head comparison with the dominant OSS peer (Umbraco) lives separately in [`./orchard-vs-umbraco.md`](./orchard-vs-umbraco.md).

---

## Umbraco

**One line**: Open-source .NET CMS dominant in European enterprise mid-market, with a separate Heartcore headless SaaS product.

**License and commercial model**
- Core CMS: MIT, free to self-host [🔗 GitHub](https://github.com/umbraco/Umbraco-CMS)
- Umbraco Cloud (managed hosting): €45/month (Starter) → €280/month (Standard) → €730/month (Professional) → Enterprise custom — prices raised effective 1 January 2026 [🔗 Umbraco pricing](https://umbraco.com/pricing/); [🔗 Annual price changes 2026](https://umbraco.com/blog/annual-price-changes-2026/)
- Umbraco Heartcore (headless SaaS): €60/month → €300/month → €1,100/month → Enterprise [🔗 Heartcore pricing](https://umbraco.com/products/umbraco-heartcore/pricing/)
- Paid add-ons: Workflow (€2,800/year), Forms, Deploy, UI Builder (€3,530/year), Commerce (€210/month)

**Adoption signals**
- Self-reported: ~500,000 active installs; ~700,000 websites [📚 [Umbraco marketing](https://umbraco.com/)] — not independently audited
- Wappalyzer: ~20,000 detected sites
- G2 Leader in CMS, Headless, and DXP categories, Winter 2026 [📚 [Umbraco G2 Leader](https://umbraco.com/blog/umbraco-recognized-as-a-g2-leader-across-cms-and-headless-in-the-winter-2026-reports/)]
- Umbraco HQ: ~140 employees (end of 2024, including part-time and interns); ~3,000 paying customers; Monterro majority PE since 2021, Bonnier Capital minority co-invest Sept 2025 [📚 [Umbraco Open Books](https://umbraco.com/about-us/open-books/); [Monterro majority stake announcement](https://umbraco.com/blog/swedish-software-growth-investor-monterro-acquires-a-majority-stake-in-umbraco/); [Bonnier Capital investment](https://www.bonnier.com/en/news/bonnier-capital-invests-in-umbraco-to-support-global-growth/)]

**Positioning**: Mid-to-large enterprise; strong in UK, Nordics, DACH, Benelux; agency-driven delivery; DXP framing since Umbraco 14.

**Architecture posture**
- ASP.NET Core MVC; document-type-driven content model
- Backoffice rebuilt from AngularJS to Web Components (Lit) in v14 (May 2024)
- Content Delivery API (JSON) since v12; Management API added v14
- **Not multi-tenant by default** — multi-site uses shared-schema root nodes
- Database: SQL Server (production), SQLite (dev); PostgreSQL and MySQL not officially supported

**Ecosystem**: 1,500+ Solution Partners; 64 Contributing Partners (2025); 113 MVPs (2025); Codegarden conference (1,200+ attendees in 2024); [Umbraco Marketplace](https://marketplace.umbraco.com/); Our-Umbraco community forum.

**Notable weaknesses (field sentiment)**
- v14/15 backoffice rewrite broke many packages; developer sentiment described as "hitting a wall" with the new extension model [🔗 [Discord community thread](https://discord-chats.umbraco.com/t/26765351/umbraco-15-bad-idea-is-it-another-case-of-far-from-finished-)]
- Update cadence described as "impossible to keep up with" — nearly weekly patch releases [🔗 [TrustRadius](https://www.trustradius.com/products/umbraco-cms/reviews/all)]
- Heartcore is a separate product with separate pricing; not a toggle within the OSS CMS

---

## Kentico Xperience

**One line**: Czech commercial DXP — proprietary, subscription-based, targeting enterprise mid-market with hybrid headless and marketing capabilities.

**License and commercial model**
- Proprietary, subscription only. No publicly listed prices.
- Third-party aggregator cites range: self-managed/licence from ~$990/month; SaaS from ~$1,990/month; up to ~$22,300/month at upper tiers [🔗 [TrustRadius pricing aggregator](https://www.trustradius.com/products/kentico/pricing)] — treat as aggregator-sourced, not vendor-confirmed
- Channel-based licensing

**Adoption signals**
- Enlyft: 0.01% market share in Web Content Management [🔗 [Enlyft](https://enlyft.com/tech/products/kentico-cms)]
- 35,000+ websites across 120 countries (vendor claim) [🔗 [kentico.com](https://www.kentico.com/)]
- ~1,400+ verified customers on FeaturedCustomers
- G2 Leader in DXP (Winter 2026); Gartner Peer Insights 4.5/5
- ~219 employees; revenue estimated ~$56.7M annually [🔗 [Craft.co](https://craft.co/kentico)]

**Positioning**: Enterprise mid-market with multi-channel needs (web, email, headless, commerce); positioned as DXP.

**Architecture posture**
- Built on ASP.NET Core; NuGet-delivered; no Web Forms
- Hybrid headless: Page Builder + headless channels with auto-generated GraphQL
- Evergreen, versionless — monthly feature releases, weekly security patches
- SaaS (single-tenant Azure) and Private Cloud deployment options
- Strong .NET API
- Commerce: **native Digital Commerce module** (prod-ready July 2025) — CMS-native, requires custom storefront, not for high-SKU retail [🔗 [Kentico Digital Commerce docs](https://docs.kentico.com/documentation/developers-and-admins/digital-commerce-setup)]
- AI: **AIRA assistant** with content generation, variations, image tagging, translation, campaign analysis [🔗 [Kentico AIRA](https://www.kentico.com/platform/aira)]

**Ecosystem**: 500+ certified partners; Partner of the Year programme; active community portal.

**Notable weaknesses**
- Pricing opacity — all deals negotiated
- Recompilation required for code changes
- Steep learning curve for content contributors
- Early 2024 security vulnerabilities (authenticated RCE chain) — patched [🔗 [SecurityWeek](https://www.securityweek.com/organizations-warned-of-exploited-cisco-kentico-zimbra-vulnerabilities/)]

---

## Progress Sitefinity

**One line**: Commercial enterprise DXP from Progress Software (NASDAQ: PRGS), acquired from Telerik in 2014; enterprise positioning with analyst recognition.

**License and commercial model**
- Proprietary; no public pricing; contact sales
- Cloud (Azure-hosted, subscription) and on-premises (licence) options
- Part of Progress's broader portfolio (OpenEdge, Telerik, Kendo UI)

**Adoption signals**
- W3Techs: <0.1% of tracked websites
- WebTechSurvey: ~4,437 live websites detected [🔗 [WebTechSurvey — Sitefinity](https://webtechsurvey.com/technology/sitefinity)]
- Gartner Magic Quadrant for DXP — appeared four consecutive years; debuted in Forrester Wave for DXP Q4 2025 [🔗 [Progress Forrester DXP Wave](https://www.progress.com/blogs/progress-forrester-dxp-wave-q4-2025)]
- Progress Software is public (NASDAQ: PRGS)

**Positioning**: Enterprise — financial services, government, healthcare, manufacturing; multi-brand, multi-site scenarios; strong personalization and marketing automation.

**Architecture posture**
- Headless-capable; .NET Core Renderer decouples front-end
- ASP.NET Core MVC rendering alongside traditional page-based approach
- Cloud (Azure) and on-premises
- Multi-site management

**Ecosystem**: Partner network smaller than Umbraco; Progress has broader .NET developer mindshare via Kendo UI / Telerik.

**Notable weaknesses**
- Support described as "hit or miss" [🔗 [Gartner Peer Insights](https://www.gartner.com/reviews/market/web-content-management/vendor/progress/product/progress-sitefinity/likes-dislikes)]
- Outdated perception from older versions persists
- Small community relative to Umbraco; forum resources thin
- Complexity in personalization rule stacking

**Note on Sitefinity / Orchard Core crossover**: A claim exists in some third-party references that Progress Telerik donated a Sitefinity licence to the Orchard Core project (this appears on the .NET Foundation project page in the context of analyst report access). No primary source from Progress, Orchard Core GitHub, or Orchard Core documentation was found to corroborate the donation. Flagged as **unverified**.

---

## DNN (DotNetNuke)

**One line**: Long-established open-source .NET CMS with a legacy codebase on ASP.NET Web Forms; MIT-licensed community platform plus commercial "Evoq" tier; facing a structural migration problem.

**License and commercial model**
- DNN Platform: MIT, free [🔗 [GitHub](https://github.com/dnnsoftware/Dnn.Platform)]
- Evoq (commercial): Contact-sales pricing; free trial

**Adoption signals**
- Self-reported (historical): 8 million+ downloads, 750,000+ websites — not independently refreshed
- W3Techs: 0.1% of tracked websites — one of the few .NET CMSes at this visibility threshold
- GitHub: 1,100 stars, 774 forks; v10.3.1 released April 2026

**Architecture posture**
- Built on ASP.NET Web Forms (historical), ASP.NET 4.x baseline
- **No .NET Core / .NET 5+ migration announced** — this is the defining structural liability
- v10 focuses on removing deprecated APIs, not migrating platform
- Module-based, large legacy extension marketplace

**Governance**: Split stewardship — DNN Software (commercial, owns Evoq) + DNN Community (dnncommunity.org, manages OSS).

**Notable weaknesses**
- ASP.NET Web Forms foundation is a dead-end
- Developer sentiment: "performance issues, security vulnerabilities, outdated tech stack, withering support community" [🔗 [symphonize.com](https://www.symphonize.com/tech-blogs/migrating-from-dnn)]
- Migration consultancies exist specifically to help organisations leave DNN
- New hiring for DNN-specific skills increasingly difficult

---

## Piranha CMS

**One line**: Lightweight, editor-friendly .NET CMS designed for embedding in ASP.NET Core applications; MIT-licensed; small but active project with tiny core team.

**License and commercial model**
- MIT; no commercial tier
- Fiscal sponsorship via Open Collective [🔗 [opencollective.com/piranhacms](https://opencollective.com/piranhacms)]

**Adoption signals**
- GitHub: 2,200 stars, 606 forks; v12.1 released March 2025
- No enterprise roster, install count, or analyst coverage
- Scott Hanselman featured it as a .NET headless CMS option [🔗 [hanselman.com](https://www.hanselman.com/blog/headless-cms-and-decoupled-cms-in-net-core)]

**Architecture posture**
- Decoupled-first; integrated MVC mode or headless REST
- NuGet-distributed; no opinionated hosting
- EF Core; multiple database support
- .NET 8 and .NET 9 supported

**Positioning**: Small-to-medium applications; developers who want embedded CMS functionality.

**Notable weaknesses**
- Bus factor — described as a "passion project"
- No commercial model = no dedicated support, no financial runway
- Sparse ecosystem compared to Umbraco or Orchard Core

---

## Squidex

**One line**: Open-source headless CMS on ASP.NET Core + MongoDB; API-first with event sourcing; cloud SaaS or self-hosted; primarily a single-developer project.

**License and commercial model**
- Core: MIT [🔗 [GitHub](https://github.com/Squidex/squidex)]
- Cloud SaaS: Free (Starter) → €19/month → €49/month → €99/month [🔗 [squidex.io/pricing](https://squidex.io/pricing)]
- Primary maintainer: Sebastian Stehle

**Adoption signals**
- GitHub: 2,500 stars, 523 forks; v7.23.0 released April 2026
- Listed in Jamstack headless CMS directory
- No disclosed customer count; pricing targets small teams

**Architecture posture**
- **Headless-only** — no traditional page rendering
- ASP.NET Core (API) + Angular (management UI)
- **MongoDB-only** — hard dependency; no SQL option (roadmap item); disqualifies SQL-only infrastructure [🔗 [Michiel Sioen — dotnet CMS 2: Squidex](https://michielsioen.be/2023-01-03-dotnet-cms-2-squidex/)]
- REST + GraphQL APIs
- Event sourcing for audit and versioning
- Docker/Kubernetes; cloud hosted in Frankfurt

**Notable weaknesses**
- MongoDB dependency constrains adoption
- Advanced features (draft workflows, versioning) reported as confusing
- Management UI cannot be extended without rebuilding from source
- Single-primary-maintainer bus factor

---

## Mixcore CMS

**One line**: Vietnam-originating open-source .NET CMS/ERP platform; ambitious roadmap but v2 has remained in alpha since 2022.

**License and commercial model**
- v1.x: MIT
- v2.x: "Mixcore Community License (MCL)" — a non-standard licence whose terms require review before commercial use [🔗 [GitHub](https://github.com/mixcore/mix.core)]

**Adoption signals**
- GitHub: 884 stars, 226 forks
- Latest stable: v2.0.0-alpha.1 (May 2022); v1.x is LTS line
- **V2 alpha since May 2022** — over three years without stable release is a significant adoption risk
- No enterprise customers or credible install count found

**Architecture posture**
- Headless + decoupled modes
- ASP.NET Core 9, EF Core 9, GraphQL 7, SignalR
- Microservices with API gateway, identity, NoSQL integration
- Multi-database: SQL Server, MySQL, ScyllaDB

**Notable weaknesses**
- V2 alpha status — three years without a stable release
- MCL license terms uncertain for commercial use
- Minimal English-language documentation
- No analyst coverage or third-party validation

---

## ABP Framework

**One line**: Opinionated ASP.NET Core application framework from Volosoft (Turkey); modular, multi-tenant, with CMS Kit bolt-on. **Primarily a development accelerator, not a content CMS.**

**Scope note**: ABP is not a CMS in the traditional sense — no content-authoring backoffice comparable to Umbraco or Orchard Core. Its CMS Kit adds blogs, comments, tags, and pages. Competes for the same *developer audience* (modular .NET line-of-business apps) but rarely appears in CMS procurement. The closest architectural analogue to Orchard Core's framework product.

**License and commercial model**
- ABP Framework (OSS): LGPL-3.0, free [🔗 [GitHub](https://github.com/abpframework/abp)]
- Commercial tiers (perpetual, 1 year updates):
  - Team: $2,999 (3 seats, 15 support incidents)
  - Business: $5,999 (3 seats, source code access to pro modules, 30 incidents)
  - Enterprise: $9,999 (3 seats, unlimited support, email)
- [🔗 [abp.io/pricing](https://abp.io/pricing)]

**Adoption signals**
- GitHub: **14,200 stars, 3,700 forks** — most-starred .NET app framework in this comparison by a significant margin
- v10.3.0 released April 2026
- Active on GitHub discussions and ABP.io community portal

**Architecture posture**
- Highly modular; application modules as NuGet packages
- **Multi-tenancy built in** (structural parallel to Orchard Core)
- Supports MVC, Blazor, Angular, React frontends
- DDD, CQRS patterns enforced
- Microservice startup template in commercial tier

**Ecosystem**: ABP.io module marketplace; ABP Studio (IDE-like tooling); ABP Suite (code generator); annual ABP conference.

**Notable weaknesses**
- UI composability does not extend to views — modules can't mix and match view fragments as Orchard Core shapes permit [🔗 [Wafi Solutions](https://www.wafisolutions.com/navigating-the-pros-and-cons-of-the-abp-framework-insights-from-developers/)]
- Steep learning curve
- LGPL-3.0 has implications for proprietary use
- CMS Kit is rudimentary compared to a dedicated CMS
- Support quality criticism in user reviews

---

## Cofoundry

**One line**: Code-first ASP.NET Core CMS, small but opinionated; appears in .NET CMS roundups as a "fringe player worth knowing."

**License and commercial model**
- MIT [🔗 [GitHub](https://github.com/cofoundry-cms/cofoundry)]
- No commercial tier

**Adoption signals**
- GitHub: ~900 stars
- Small community; sparse tracking data

**Positioning**: Code-first for developer-led projects; not included in analyst coverage.

Included here as a **scope-awareness note** — small-but-real .NET CMSes continue to appear and warrant a line in any complete survey.

---

## Comparison table

| | Orchard Core | Umbraco | Kentico Xperience | Sitefinity | DNN Platform | Piranha CMS | Squidex | Mixcore | ABP Framework |
|---|---|---|---|---|---|---|---|---|---|
| **Primary type** | Modular CMS + framework | Traditional CMS + optional headless | DXP (hybrid headless) | DXP (headless-capable) | Traditional portal CMS | Embeddable/headless | Headless-only | Headless/decoupled | App framework + CMS Kit |
| **License (OSS)** | BSD-3-Clause | MIT | Proprietary | Proprietary | MIT | MIT | MIT | MIT (v1) / MCL (v2) | LGPL-3.0 |
| **Commercial tier** | None first-party | Cloud hosting tiers | Subscription only | Subscription only | Evoq (contact) | None | Cloud SaaS tiers | None | $2,999–$9,999 |
| **Entry price** | Free | Free OSS; €45/mo cloud | ~$990/mo (est.) | Contact sales | Free OSS | Free | Free OSS; €19/mo cloud | Free | Free OSS; $2,999 commercial |
| **GitHub stars** | 8,066 | ~4,000 | N/A (proprietary) | N/A (proprietary) | 1,100 | 2,200 | 2,500 | 884 | 14,200 |
| **Steward** | .NET Foundation + Lombiq | Umbraco HQ (Denmark) | Kentico Software (CZ) | Progress Software (US, NASDAQ) | DNN Software + DNN Community | Single maintainer | Single maintainer | Small team (Vietnam) | Volosoft (Turkey) |
| **Multi-tenant** | Yes (first-class) | No (manual) | No (standard) | Limited | No | No | No | Yes (claimed) | Yes (built-in) |
| **Headless story** | GraphQL + REST; dedicated starter | Heartcore SaaS + Delivery API v14+ | Hybrid with auto-gen GraphQL | .NET Core Renderer | Minimal | Integrated or REST | Only headless | Headless + decoupled | CMS Kit basic only |
| **.NET generation** | ASP.NET Core | ASP.NET Core | ASP.NET Core | ASP.NET Core | ASP.NET 4.x (Web Forms) | ASP.NET Core | ASP.NET Core | ASP.NET Core 9 | ASP.NET Core |
| **Analyst coverage** | None | G2 Leader; Gartner reviews | Gartner MQ DXP; G2 Leader | Gartner MQ DXP; Forrester Wave | G2 reviews only | None | None | None | None |
| **Governance risk** | Single-consultancy concentration (Lombiq) | Umbraco HQ PE-backed | Commercial steward | Public company portfolio | Web Forms dead-end | Bus factor | Bus factor | V2 alpha stuck | Commercial steward |

> 📚 Full source list follows each vendor section above. Orchard Core figures from [GitHub API](https://api.github.com/repos/OrchardCMS/OrchardCore) and research documents in this knowledge graph.

---

## Gaps

- **Sitefinity / Orchard Core licence donation claim** — surfaced in external materials but not corroborated from Progress Software or Orchard Core primary sources.
- **Current Kentico pricing** — all aggregator figures; the vendor's pricing PDF is not publicly accessible.
- **Umbraco marketplace package count** — the marketplace page did not return parseable content during research; the 240+ figure cited is from a 2023 source.
- **DNN .NET Core migration plans** — GitHub discussions explicitly do not address migration; absence of evidence is not conclusive, but the signal is clear that no cross-platform move is in progress.
- **Mixcore MCL license terms** — full text not reviewed; adopters should verify before commercial use.
- **Umbraco revenue** — the $12.7M figure from GetLatka was not cross-checked against authoritative Danish financial filings (Virk).
- **Squidex SQL support roadmap** — cited as future item with no timeline.
- **NuGet download triangulation** — not queried for any vendor in this research; would give a cleaner adoption signal for OSS products than stars or Wappalyzer alone.
- **Contensis (Zengenti)** — a UK-based commercial .NET headless CMS not covered here; appears in UK enterprise procurement; low public profile.

---

## Source incentives

| Source | Incentive | How to read |
|---|---|---|
| Vendor product pages | Marketing | Useful for features and pricing; optimistic on positioning |
| Vendor press releases | Marketing | Launch announcements — features may be preview or GA; verify in docs |
| Gartner / Forrester | Vendor fees for inclusion and advisory | Category-shaping; inclusion criteria favour companies that can pay |
| G2 / Capterra / TrustRadius | Self-selected reviewers; review-solicitation campaigns | Useful for sentiment direction, not absolute quality |
| W3Techs / BuiltWith / Wappalyzer / Enlyft | Detection-based; data-broker signals | Internally consistent but undercounts headless deployments |
| Craft.co / GetLatka / Tracxn | Financial aggregators | Rough order-of-magnitude; methodology opaque |
| CMSWire / Mark Demeny / DXP.WTF | Independent analysts, small firms | Generally candid; less rigorous than Gartner/Forrester |
| Reddit / community forums | Developer sentiment, anecdotal | Captures friction that vendor sites suppress |
| GitHub API | No agenda | Primary source |

---

## Related

- [`orchard-vs-umbraco.md`](./orchard-vs-umbraco.md) — deep head-to-head on the single most comparable peer
- [`../organisation/framework-vs-cms-identity.md`](../organisation/framework-vs-cms-identity.md) — why Orchard Core's peer set also includes ABP Framework
- [`../trends/composable-dxp-position.md`](../trends/composable-dxp-position.md) — analyst category where most of these vendors compete (or don't)
- [`../trends/ai-in-cms.md`](../trends/ai-in-cms.md) — AI feature matrix spanning the same vendor set
- [`../trends/commerce-content-convergence.md`](../trends/commerce-content-convergence.md) — commerce capability comparisons
