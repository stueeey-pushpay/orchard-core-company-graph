---
description: Deep head-to-head comparison of Orchard Core and Umbraco — the dominant OSS .NET CMS — across architecture, content modeling, editor UX, developer experience, licensing, ecosystem, adoption, governance, performance, and AI
tags: [research, competitive, orchard-core, umbraco, comparison]
audience: { human: 40, agent: 60 }
purpose: { research: 90, reference: 10 }
---

# Orchard Core vs Umbraco

Research for readers needing a **rigorous dimension-by-dimension comparison** between Orchard Core and the dominant OSS .NET CMS. Structured for verification — every dimension has primary sources where available, field sentiment where primary sources are silent, and gaps where neither is reliable.

## Context

Umbraco is the dominant open-source .NET CMS by every measurable adoption signal. When developers evaluate Orchard Core they almost always have Umbraco as the reference point. This document is the deep version of that comparison — 10 dimensions, each with a section, followed by a final matrix.

Two standing source-criticism notes apply throughout:

- **Umbraco's marketing is polished and professionally optimistic.** Numbers like "500k active installs" and "700k+ sites" come from Umbraco HQ and are not independently audited.
- **Orchard Core has almost no equivalent marketing function.** Community-generated comparisons skew toward developer audiences and often echo each other.
- **Third-party aggregators** (Wappalyzer, W3Techs, BuiltWith) detect only client-side fingerprints; any CMS deployed in headless mode is systematically undercounted.

---

## 1. Architecture

### Orchard Core

Framework-first design: a modular, multi-tenant ASP.NET Core application framework with a CMS built on top. Multi-tenancy is native — a single deployment hosts multiple tenants with isolated databases (or shared databases with table-prefix separation), independent enabled feature sets, separate themes, and distinct user stores. [📄 [GitHub — OrchardCMS/OrchardCore](https://github.com/OrchardCMS/OrchardCore); 🔗 [Code Maze — Multitenancy with Orchard Core](https://code-maze.com/dotnet-multitenancy-with-orchard-core/)]

Three documented CMS deployment modes:

- **Full CMS** — coupled front-end and back-end, theme-driven
- **Decoupled** — CMS back-end + custom Razor/controller front-end
- **Headless** — pure back-end; content via GraphQL and REST; dedicated starter recipe

> 📚 [Orchard Core Docs — Create a Decoupled CMS site](https://docs.orchardcore.net/en/main/guides/decoupled-cms/).

Database layer: YesSql (document abstraction over relational databases). Supported: SQL Server, PostgreSQL, MySQL, SQLite.

Hosting: self-host on any .NET Core platform (Windows, Linux, macOS, containers). No first-party SaaS. DotNest (Lombiq) fills the SaaS gap.

### Umbraco

Traditional monolithic CMS; migrated from ASP.NET to ASP.NET Core in version 9 (2021). Content-type driven rather than module-composition driven. Backoffice rebuilt from AngularJS to Web Components (Lit) in version 14 (May 2024) — a significant architectural break.

> 📚 [CMS Critic — Umbraco 14](https://cmscritic.com/umbraco-14-blossoms-with-a-fresh-architecture-delivering-enhanced-customization-and-extensibility).

**Multi-tenancy**: no native architecture equivalent. Multi-site is achieved by hosting multiple root nodes under one installation (shared database, shared schema, shared backoffice) or running entirely separate installations.

> 📚 [Umbraco Docs — Multisite Setup](https://docs.umbraco.com/umbraco-cms/tutorials/multisite-setup).

Headless: Content Delivery API shipped in OSS since v12 (opt-in); Management API added v14. Umbraco Heartcore is the dedicated headless SaaS.

Database: SQL Server (production) and SQLite (development/testing) only. PostgreSQL and MySQL are not officially supported.

> 📚 [GitHub discussion — PostgreSQL support](https://github.com/umbraco/Umbraco-CMS/discussions/12437).

Hosting: Self-host or Umbraco Cloud (managed, Azure-backed); Heartcore for headless-only SaaS.

### Architecture — where they diverge

Orchard Core's multi-tenancy and modular-composition model has **no Umbraco equivalent**. A developer building a SaaS platform that needs isolated tenant sites on a single deployment has a direct framework-level answer in Orchard Core and must engineer a workaround (or separate installations) in Umbraco. Umbraco's advantage is the coherence that comes from a more unified architecture: less to assemble, fewer moving parts.

Database-engine support is the second architectural divergence: Orchard Core's PostgreSQL support is officially maintained; Umbraco users on PostgreSQL-primary infrastructure must either migrate to SQL Server or operate unofficially.

---

## 2. Content modeling

### Orchard Core

Content types are composed of **content parts** (reusable behavioural units) and **content fields** (typed scalar data, always attached to a part or to a same-named wrapper part). Built-in parts include Title, Autoroute, Body, Markdown, HtmlBody, Bag (for hierarchical nesting), List. Fields include Boolean, Date, Link, LocalizationSet, Media, Numeric, Text, Time.

> 📚 [Orchard Core Docs — Content Fields](https://docs.orchardcore.net/en/main/reference/modules/ContentFields/).

Content types can be defined in UI, in recipes (JSON), or in code. Runtime-modifiable without recompilation. The parts-and-fields composition is powerful but has a steeper conceptual ramp.

### Umbraco

Content types are **Document Types** with **properties**. Each property has an assigned **editor** (Data Type) that can be reused across document types. **Compositions** allow shared property groups (analogous to Orchard parts, but shared schema not shared behaviour). **Element Types** are Document Types without templates, used as nested content in Block List or Block Grid editors — the main pattern for rich page composition.

> 📚 [Umbraco Docs — Defining Content](https://docs.umbraco.com/umbraco-cms/fundamentals/data/defining-content).

Content tree is hierarchical: Document Types constrain which child types can exist under them. Intuitive for editors, constraining for developers wanting flat or graph-shaped relationships.

### Content modeling — contrast

| | Orchard Core | Umbraco |
|---|---|---|
| Primary metaphor | Parts + Fields compose content types | Document Types with Properties |
| Runtime modifiable | Yes | Yes |
| Code, UI, or recipe | All three | UI-first; code supported |
| Hierarchy model | Flat by default | Tree (parent-child constraints) |
| Reuse pattern | Part composition | Compositions (shared property groups) |
| Rich in-page composition | Bag part + lists; can be verbose | Block List / Block Grid (polished) |

Orchard Core's model is more powerful for complex programmatic content architectures. Umbraco's model is more immediately legible for editors and project managers.

---

## 3. Editor experience

### Orchard Core

The admin interface presents a unified sidebar with many items (widely cited as approximately 30 visible menu options depending on enabled features — a consequence of modular architecture where each module may add admin menu items).

> 🔗 [Saffron Tech comparison](https://www.saffrontech.net/blog/umbraco-vs-orchard) — note: Saffron is a comparison-content site with unknown affiliation.

Content localization uses `LocalizationPart` which must be manually attached to each content type. A bulk attachment option was added in March 2026. [🔗 [Orchard Dojo — This Week in Orchard, 27 Mar 2026](https://orcharddojo.net/blog/orchard-harvest-2026-location-bulk-option-for-attaching-localization-part-to-content-types-this-week-in-orchard-27-03-2026)]

**Workflow**: Orchard Core does not ship a content-approval workflow in the core package. Community and Lombiq extensions exist. This is a documented gap versus Umbraco Workflow.

**Media**: Azure Blob and Amazon S3 storage backends; CDN support; ImageSharp-based processing. Local ImageSharp cache has acknowledged quota management gaps. [📄 [GitHub issue #4950](https://github.com/OrchardCMS/OrchardCore/issues/4950)]

**Honest sentiment**: Community comparisons consistently place Orchard Core lower than Umbraco on editor ergonomics. The admin is capable but complex. No major contradictory evidence was found.

### Umbraco

Umbraco's backoffice has historically been its most cited strength. The separation into Content / Media / Settings / Members sections is intuitive; editors unfamiliar with CMSes can navigate with minimal training. [🔗 [G2 Reviews](https://www.g2.com/products/umbraco/reviews)]

**Umbraco 14 rebuild**: the backoffice was rewritten to Web Components. At release the community was sharply critical — inline editing broken, content saves failing, extension documentation described as "in a deplorable state." Developers recommended staying on Umbraco 13 for six months. [🔗 [Our Umbraco Forum — umbraco 14 is not ready](https://our.umbraco.com/forum/using-umbraco-and-getting-started/114543-umbraco-14-is-not-ready)] One hosting provider (Umbhost) publicly refused to support v14 migrations citing these concerns. [🔗 [Umbhost — why we won't be offering Umbraco V14 builds](https://umbhost.net/us/blog/2024/05/umbraco-v14-why-we-wont-be-offering-builds-migrations-or-support)] By v15–v17 the situation stabilised.

**Workflow**: Umbraco Workflow is a first-party paid add-on at €2,800/year (multi-stage approval, audit trails, granular permissions). [🔗 [Workflow product page](https://umbraco.com/products/add-ons/workflow/)]

**Localization**: first-class, native multi-language; simpler to configure than Orchard Core's part-attachment model.

**Accessibility**: Umbraco 17 had a focused WCAG review with an external accessibility consultant. [🔗 [Umbraco 17 LTS release](https://umbraco.com/blog/umbraco-17-lts-release/)]

### Editor experience — honest gap

Umbraco's backoffice is widely regarded as superior for non-developer editors. The v14 launch damaged this reputation temporarily; recovery appears substantive by v17. The Orchard Core gap on editor ergonomics remains real and is one of the most frequently cited reasons in third-party comparisons for choosing Umbraco over Orchard Core.

---

## 4. Developer experience

### Orchard Core

**Templating**: Two approaches — **Liquid** (safe-sandbox, editable in the admin, no recompile) and **Razor** (full C#, full Visual Studio debugging, requires deploy). Architectural distinction: Liquid when editors/admins modify templates; Razor when developer-controlled themes.

> 📚 [GitHub Discussion — Razor Pages vs Liquid templates](https://github.com/OrchardCMS/OrchardCore/discussions/6964).

**Extensibility**: The module system is the primary extension model. Every feature is a module — including core CMS features. Third-party modules are NuGet packages.

**Docs quality**: Official docs at docs.orchardcore.net are community-maintained with uneven depth. Orchard Dojo (Lombiq) provides substantial supplementary resources. Overall documentation surface is smaller than Umbraco's.

**Testing**: Functional test infrastructure exists; Lombiq's UI Testing Toolbox provides Selenium-based automation with ZAP security scanning.

**Release cadence**: Patch releases every 2–4 weeks; minor versions every 3–4 months; major versions infrequent. Strict semantic versioning. [📄 [GitHub Releases](https://github.com/OrchardCMS/OrchardCore/releases)]

**Upgrade experience**: Strictly versioned releases make patch upgrades low-risk. Majors come with migration guides. 1.x → 2.x (September 2024) required an intermediate step through 1.8 before the System.Text.Json pivot in 2.0.

### Umbraco

**Templating**: Razor Views and Partial Views. Macros were removed in Umbraco 14. Block Grid and Block List editors replaced nested content patterns.

**Extensibility in the backoffice** changed substantially in v14: extensions now use TypeScript/Lit/Vite and the Umbraco UI Library. **Every existing AngularJS backoffice extension required a full rewrite.** [🔗 [kjac.dev — Migrating extensions from Umbraco 13 to 17](https://kjac.dev/posts/migrating-extensions-from-umbraco-13-to-17/)] The package ecosystem experienced a compatibility crisis during the v14 transition.

**Release cadence**: Major versions twice per year; minor every 6 weeks; patch on demand. LTS every fourth major (every 2 years), aligned with .NET LTS. [🔗 [Umbraco versioning and release cadence](https://umbraco.com/products/knowledge-center/versioning-and-release-cadence/)] Two majors per year is aggressive — it creates real ecosystem maintenance burden.

**Docs quality**: docs.umbraco.com is more comprehensive and better structured than Orchard Core's equivalent. Editors' Manual, API reference, and upgrade guides are all present. The v14 extension-docs regression was specific and appears to have improved.

**Upgrade experience**: Twice-yearly majors mean projects can face breaking changes twice a year. User reviews on TrustRadius and G2 cite upgrade complexity as a recurring complaint. [🔗 [TrustRadius — Umbraco CMS reviews](https://www.trustradius.com/products/umbraco-cms/reviews/all)]

### Developer experience — honest gap

Umbraco docs are more mature; Orchard Core's breaking-change surface is smaller; both are capable .NET Core platforms. On ramp-up time, third-party comparison articles [🔗 [Saffron Tech](https://www.saffrontech.net/blog/umbraco-vs-orchard); [Tangent Technologies](https://tangenttechnologies.ca/blog/umbraco-vs-orchard/)] and review aggregators consistently cite Orchard Core's learning curve as steeper than Umbraco's — attributable to document-depth parity gaps and to a larger set of load-bearing abstractions (shells, shapes, YesSql, recipes, part/field composition). A developer comfortable with both can work productively in either, but they are different enough that direct skill transfer is limited.

---

## 5. Licensing and commercial model

### Orchard Core

- **License**: BSD-3-Clause (permissive). [📄 [GitHub — LICENSE](https://github.com/OrchardCMS/OrchardCore/blob/main/LICENSE.txt)]
- **.NET Foundation** project — custodial governance, not operational.
- No paid tiers for the software itself.
- No first-party SaaS. **DotNest** (Lombiq) fills the gap — 7,200+ sites created since 2014, free tier on `*.dotnest.net`, custom-domain support as primary paid feature.
- Commercial activity routed through Lombiq (development, consulting, training, hosting).

### Umbraco

- **License**: MIT (permissive).
- **Umbraco HQ** — private company (Denmark), PE-backed (Bonnier Ventures, Sept 2025), ~150 employees, ~3,000 paying customers, $9.13M raised across 3 rounds.

| Product | Price (from vendor pricing pages at time of writing — verify current) |
|---|---|
| Umbraco Cloud Starter | €45/month (from 1 Jan 2026) |
| Umbraco Cloud Standard | €280/month (from 1 Jan 2026) |
| Umbraco Cloud Professional | €730/month (from 1 Jan 2026) |
| Umbraco Heartcore Starter | €60/month |
| Umbraco Heartcore Standard | €300/month |
| Umbraco Heartcore Professional | €1,100/month |
| Umbraco Forms | €265/year |
| Umbraco Workflow | €2,800/year |
| Umbraco Deploy (on-prem) | €970/year |
| Umbraco UI Builder | €3,530/year |
| Umbraco Commerce | €210/month |
| Professional Support | €10,500/year |
| Enterprise Support | €17,900/year |

> 📚 [Umbraco pricing](https://umbraco.com/pricing/), [Cloud pricing](https://umbraco.com/products/umbraco-cloud/pricing/), [Heartcore pricing](https://umbraco.com/products/umbraco-heartcore/pricing/), [Annual price changes 2025](https://umbraco.com/blog/annual-price-changes-2025/). Prices increase annually.

### Licensing comparison — summary

The "free" CMS is genuinely free in both cases. The cost gap widens dramatically once you add managed hosting, content workflow, or commerce. A mid-market Umbraco Cloud Standard + Workflow + Forms setup is approximately €5,880/year before development. The equivalent Orchard Core setup is self-hosted (infrastructure cost only) with community-sourced or Lombiq-sourced extensions.

The trade-off is **infrastructure management vs per-feature licensing**, not free vs paid.

---

## 6. Ecosystem and community

### Orchard Core

| Signal | Value |
|---|---|
| GitHub stars | 8,066 |
| GitHub forks | 2,561 |
| Contributors (lifetime) | 150+ |
| Conference | Orchard Harvest (annual; Las Vegas 2024, Prague 2025) |
| Weekly content | Orchard Dojo — "This Week in Orchard" |
| Community hub | [Orchard Dojo](https://orcharddojo.net/) (Lombiq-operated) |
| Formal MVP programme | **No** |
| Certification programme | **No** (Lombiq training exists independently) |
| Module marketplace | [marketplace.orchardcore.net](https://marketplace.orchardcore.net/) (connection issues during research) |
| Commercial ecosystem | Dominated by Lombiq; smaller contributions from independents and CrestApps |
| Job market signal | **Weak** — search results dominated by unrelated companies named "Orchard" |

### Umbraco

| Signal | Value |
|---|---|
| GitHub stars | ~5,200 |
| Contributors (lifetime) | Larger |
| Conference | Codegarden (annual, 1,200+ attendees 2024) + 67 worldwide meetups |
| Community hub | [Our Umbraco](https://our.umbraco.com/) |
| Formal MVP programme | **Yes** — 113 MVPs (2025) |
| Certification programme | **Yes** — partner certification with minimum developer counts |
| Partner programme | Silver / Gold / Platinum agency tiers |
| Contributing Partners | 46 in 2024 |
| Marketplace | [Umbraco Marketplace](https://marketplace.umbraco.com/) — 240+ packages (2023 count) |
| Job market signal | **Clear** — dedicated job boards (UmbracoDeveloper.com, Our-Umbraco forum); UK totaljobs shows 25+ roles |
| Umbraco US Foundation | Nonprofit for US community education/events |

> 📚 [Umbraco MVPs 2025](https://umbraco.com/blog/the-umbraco-mvps-2025/); [Contributing Partners 2024](https://umbraco.com/blog/announcing-umbraco-contributing-partners-2024/); [Umbraco Community Quarterly July 2024](https://umbraco.com/blog/umbraco-community-quarterly-july-2024).

### Ecosystem — honest gap

Umbraco's ecosystem is measurably larger by every available metric. The gap is significant and is not primarily a detection artefact.

---

## 7. Adoption

| Source | Orchard Core | Umbraco | Notes |
|---|---|---|---|
| Wappalyzer | ~4,500 detected sites | ~20,000 detected sites | Headless undercount for both |
| W3Techs | <0.1% | <0.1% (one source cites 0.05%) | Both below detection threshold as percentage |
| Vendor self-reported | ~5,000 (cited in third-party comparisons, no traceable origin) | ~500k active installs / ~700k sites | Neither independently audited |
| DotNest SaaS | 7,200+ created since 2014 | N/A | Lombiq-operated; all historical tenants |

**Notable named deployments:**
- Orchard Core (via Wappalyzer): euprava.gov.rs (Serbian gov), account.meritain.com (US health insurance), boxnow.gr
- Umbraco (via Wappalyzer): search.brave.com, allabolag.se, mondialrelay.fr, cinemark.com, dubailand.gov.ae

> 📚 [Wappalyzer — Orchard Core](https://www.wappalyzer.com/technologies/cms/orchard-core/); [Wappalyzer — Umbraco](https://www.wappalyzer.com/technologies/cms/umbraco/).

Orchard Core's true adoption is not publicly verifiable. The gap versus Umbraco in absolute terms is nonetheless real and large.

See [`../organisation/adoption-and-vitality.md`](../organisation/adoption-and-vitality.md) for deeper triangulation.

---

## 8. Governance

| Dimension | Orchard Core | Umbraco |
|---|---|---|
| Primary entity | .NET Foundation project; no company | Umbraco HQ (Denmark, private) |
| Decision-making | BDFL convention (Sébastien Ros); working group in practice | Product-led by Umbraco HQ |
| Commercial backbone | Lombiq (third-party consultancy) | Umbraco HQ (first-party) |
| Funding | Contributor employers (Microsoft, Lombiq, individuals) | Product revenue + PE investment |
| Bus factor | Concentrated in Ros + Lombiq | Lower (150-person company, PE-backed) |
| Formal charter | Not published | Not published; commercial hierarchy substitutes |
| Contributing Partners programme | No | 46 Contributing Partners (2024) |

Detailed governance analysis in [`../organisation/governance-and-stewardship.md`](../organisation/governance-and-stewardship.md).

---

## 9. Performance and scale

### Orchard Core

- ASP.NET Core + YesSql; first-class support for output caching, Redis distributed caching, CDN fronting
- Media: Azure Blob / S3; Cloudflare-compatible CDN; ImageSharp processing (local cache quota management acknowledged as gap)
- **No public benchmark data found.** Claims of performance issues "as pages increase" in third-party comparisons [🔗 [Tangent Technologies comparison](https://tangenttechnologies.ca/blog/umbraco-vs-orchard/)] are not sourced and may reflect Orchard 1.x experience rather than Orchard Core
- No production case studies at very-high-traffic scale publicly documented

### Umbraco

- Umbraco Cloud SLA: Enterprise plan 99.95% availability
- Heartcore uses Cloudflare CDN at all tiers
- Known enterprise users (cinemark.com, brave.com search) suggest meaningful production scale
- User reviews cite performance as a strength relative to general-purpose CMSes; benchmarks not public

### Performance — honest gap

**No independent, methodologically sound benchmark comparing the two at comparable workloads is publicly available.** Claims from vendor comparisons or blog posts should be treated as unverified. Both are ASP.NET Core applications; relative performance at any given workload depends far more on deployment architecture, caching configuration, and query design than on the CMS framework itself.

---

## 10. AI story

### Orchard Core

- **Gurubase.io/g/orchard-core** — external third-party hosted RAG Q&A assistant trained on the repo, docs, and Orchard Dojo. Badge-linked from README but not a product integration. [🔗 [Gurubase](https://gurubase.io/g/orchard-core); [Orchard Dojo — intro](https://orcharddojo.net/blog/introducing-orchard-core-guru-on-gurubase-io-improve-audit-trail-views-this-week-in-orchard-10-01-2025)]
- **DotNest AI modules** (Lombiq hosting platform) — experimental CrestApps-built modules: AI Connection Management, AI Chat, AI Agent capable of managing content types/items/features/users. BYO API keys. [🔗 [DotNest announcement](https://dotnest.com/blog/orchard-core-integrated-ai-modules-now-available)]
- **CrestApps OrchardCore AI** (third-party, Mike Alhayek, MIT-licensed) — the primary ecosystem response. Includes MCP Client, Knowledge Base Indexing (RAG), AI Agent capabilities, multiple provider integrations (Azure OpenAI, OpenAI, Azure AI Inference, Ollama). [🔗 [GitHub](https://github.com/CrestApps/CrestApps.OrchardCore)]
- **OrchardCore.Indexing Vector type** (first-party, added August 2025) — infrastructure for embedding-based similarity indexing. Not an end-user AI feature. [🔗 [Orchard Dojo — vector indexing](https://orcharddojo.net/blog/orchard-harvest-2025-tickets-on-sale-add-vector-and-complex-document-type-support-to-allow-indexing-complex-objects-this-week-in-orchard-08-08-2025)]
- **No first-party AI authoring assistant, alt-text generation, AI translation, image generation, auto-tagging, or personalization.**

### Umbraco

- **Umbraco MCP Server** (announced at Codegarden 2025, Q2) — 315+ Management API endpoints per Umbraco's docs; standardised interface for AI tools (Claude, Cursor, Copilot) to read and act on Umbraco. Experimental, distributed via npm per Umbraco's documentation. [🔗 [Unveiling Umbraco MCP Server](https://umbraco.com/blog/unveiling-umbraco-mcp-server/)]
- **Umbraco.AI.Prompt** (GA Feb 2026) — predefined field-level actions: translation, tagging, alt-text, copy assistance. Open-sourced. [🔗 [Umbraco — AI, intentionally](https://umbraco.com/blog/ai-intentionally/)]
- **Umbraco.AI.Agent / Copilot** (GA Feb 2026) — context-aware backoffice chat. Agent-level capabilities in roadmap for Q2 2026.
- **Editor MCP** — purpose-built AI for editorial teams (drafting, rewriting, translating, SEO metadata, media work), fully hosted by Umbraco.
- **Content Delivery MCP** — read-only LLM access to published Umbraco content.
- **Umbraco Compose** (launched Feb 2026) — SaaS orchestrating content from CMS, PIM, CRM, DAM, ERP via unified GraphQL API; positioned as AI-ready content layer.

### AI story — honest gap

Umbraco's AI investment is materially larger, more systematically roadmapped, and more editorially integrated. Orchard Core's story is **ecosystem-concentrated in one maintainer** (CrestApps / Mike Alhayek) with no first-party end-user AI features. For AI tools that operate on the CMS content management API, Umbraco ships a first-party offering (Prompt GA Feb 2026; MCP Server experimental from Q2 2025); Orchard Core's equivalent is experimental third-party modules requiring BYO API keys.

Full treatment in [`../trends/ai-in-cms.md`](../trends/ai-in-cms.md).

---

## Final matrix

| Dimension | Orchard Core | Umbraco | Source quality |
|---|---|---|---|
| License | BSD-3-Clause | MIT | High |
| Multi-tenancy | First-class | Not native | High |
| Headless / API | GraphQL + REST built-in; Headless recipe | Content Delivery API v12+; Management API v14+; Heartcore SaaS | High |
| Database engines | SQL Server, PostgreSQL, MySQL, SQLite | SQL Server, SQLite only | High |
| Hosting / SaaS | Self-host only (DotNest is third-party) | Self-host + Umbraco Cloud + Heartcore | High |
| Content modeling | Parts + Fields, powerful code-oriented | Document Types + Properties, editor-oriented | High |
| Editor experience | Complex admin; no built-in workflow | Cleaner backoffice (post-v14 recovery); paid Workflow | Medium (qualitative) |
| Localization | LocalizationPart per-type; core feature | First-class native multi-language | High |
| Templating | Liquid + Razor | Razor only (Macros removed v14) | High |
| Dev docs quality | Uneven; Lombiq's Orchard Dojo supplements | More comprehensive; structured | Medium |
| Release cadence | Patch 2–4w; minor 3–4m; major rare | Patch as needed; minor 6w; major 2×/yr; LTS 2yr | High |
| Breaking-change frequency | Low | High (two majors/year; v14 broke ecosystem) | High |
| GitHub stars | 8,066 | ~5,200 | Medium (weak proxy) |
| Wappalyzer detected | ~4,500 | ~20,000 | Medium |
| Claimed installs | ~5,000 (unsourced) | ~500k (HQ-reported, unaudited) | Low |
| Job market signal | Very weak | Clear | Medium |
| Ecosystem / marketplace | Smaller; Lombiq-anchored | Larger; formal partner network | Medium |
| Governance | BDFL + .NET Foundation + Lombiq | Umbraco HQ + Contributing Partners | Medium |
| Bus factor | Higher | Lower | Medium |
| First-party SaaS | None | Umbraco Cloud + Heartcore | High |
| AI first-party | None (Vector type is infra only) | Prompt + Agent shipping; MCP Server; Compose | High |
| Commerce first-party | OrchardCore.Commerce (229 stars, Lombiq-stewarded, MIT) | Umbraco Commerce (€210/month, first-party) | High |
| Managed hosting pricing | DotNest free tier + low-cost custom domain | Cloud €45–€730+/mo (from Jan 2026); add-ons | High |

---

## Gaps

1. **True Orchard Core install base** — no primary-source figure. Wappalyzer's 4,500 is a detection count.
2. **Umbraco's 500k claim** — self-reported by HQ, definition not disclosed.
3. **Performance benchmarks** — no public methodology-disclosed comparison.
4. **DotNest pricing tiers** — public pages reference free tier + custom domain; specific paid tier prices not surfaced.
5. **Umbraco marketplace current package count** — 240+ figure is from 2023.
6. **Orchard Core enterprise case studies** — no high-traffic case studies comparable to Umbraco's named enterprise customers.
7. **Heartcore AI specifics** — beyond the platform-level MCP Server, Heartcore-specific AI features not detailed.
8. **NuGet download triangulation** — not queried; stronger adoption signal than stars.
9. **Job market** — search for Orchard Core developer roles is contaminated by unrelated companies named "Orchard"; targeted terms (`OrchardCMS`, `YesSql`) might give cleaner data.

---

## Source incentives

| Source | Incentive |
|---|---|
| Umbraco.com marketing | Vendor positioning; optimistic on adoption, AI, commercial traction |
| Umbraco HQ blog posts | Same |
| Lombiq / Orchard Dojo | Dominant OC commercial contributor; favourable framing toward Orchard Core |
| Third-party comparisons (Saffron, Tangent, Aegona) | Often thin research, inconsistent, unknown affiliations |
| Our Umbraco forum | Community; not vendor-controlled; more reliable for qualitative sentiment |
| Umbhost v14 blog post | Commercial Umbraco host's business decision; credible technical evidence of specific v14 problems |
| G2 / TrustRadius / Capterra | User-generated; unhappy-reviewer bias |
| Wappalyzer / W3Techs | Detection-based; systematic but undercounts headless |
| Tracxn / PitchBook | Financial aggregators; reliable for disclosed rounds |

---

## Related

- [`dotnet-cms-landscape.md`](./dotnet-cms-landscape.md) — where Umbraco and Orchard Core sit in the broader .NET CMS field
- [`../organisation/governance-and-stewardship.md`](../organisation/governance-and-stewardship.md) — the governance contrast in full
- [`../organisation/adoption-and-vitality.md`](../organisation/adoption-and-vitality.md) — adoption triangulation
- [`../organisation/lombiq-and-ecosystem-economics.md`](../organisation/lombiq-and-ecosystem-economics.md) — Orchard Core's commercial ecosystem is one consultancy; Umbraco's is many agencies
- [`../trends/ai-in-cms.md`](../trends/ai-in-cms.md) — AI-feature picture across the market
- [`../trends/commerce-content-convergence.md`](../trends/commerce-content-convergence.md) — commerce product comparison in detail
