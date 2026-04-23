---
description: Research on the dual identity of Orchard Core as both an application framework and a CMS — why this framing matters for procurement, hiring, competitive positioning, and evaluation
tags: [research, organisation, identity, framework, cms, orchardcore]
audience: { human: 50, agent: 50 }
purpose: { research: 80, reference: 20 }
---

# Framework vs CMS Identity

Research for readers who need to resolve an ambiguity that runs through every conversation about Orchard Core: **is it a CMS or a framework?** The honest answer is "both, deliberately, and the distinction matters." Ignoring it produces bad competitive comparisons, miscast job descriptions, and wrong procurement category fits.

## Context

The project itself states the dual identity plainly in its primary-source README. The README opens by defining Orchard Core as an open-source modular, multi-tenant application framework and CMS, then separates the two products:

> - *__Orchard Core Framework__: An application framework for building modular, multi-tenant applications on ASP.NET Core.*
> - *__Orchard Core CMS__: A Web Content Management System (CMS) built on top of the Orchard Core Framework.*

> 📄 [OrchardCMS/OrchardCore README](https://github.com/OrchardCMS/OrchardCore/blob/main/README.md).

This is not a marketing hedge. It is a structural fact about how the code is organised and distributed. The framework ships as independent NuGet packages; applications can consume it without any of the CMS modules enabled. The CMS is one possible application of the framework — the best-documented one, but not the only one.

Two consequences follow. First, the **addressable competitive set is not one market** — it is two partially overlapping markets. Second, the **evaluation criteria that matter depend on which product is being evaluated** — features, editor UX, and content-modeling semantics dominate the CMS comparison; multi-tenancy, modularity, extensibility, and platform primitives dominate the framework comparison.

---

## The evidence for dual identity

### Package structure

The NuGet surface splits cleanly:

| Package | Purpose | Belongs to |
|---|---|---|
| `OrchardCore.Application.Cms.Targets` | Full CMS application | CMS product |
| `OrchardCore.Application.Mvc.Targets` | Framework without CMS modules | Framework product |
| `OrchardCore.Modules` | Module host and tenant shell infrastructure | Framework |
| `OrchardCore.DisplayManagement` | Shape-based display system | Framework |
| `OrchardCore.ContentManagement` | Content types, parts, fields | CMS |
| `OrchardCore.Data` / `OrchardCore.Data.YesSql` | YesSql document abstraction | Framework |

The distinction is maintained at the package layer. A framework-only app references `OrchardCore.Application.Mvc.Targets`; a CMS app references `OrchardCore.Application.Cms.Targets`.

> 📚 The project's [**Create a Modular ASP.NET Core application**](https://docs.orchardcore.net/en/main/guides/create-modular-application-mvc/) guide shows the framework-only path explicitly.

### Deployment mode taxonomy

The docs identify three documented CMS deployment modes — and they amount to an increasing-decoupling ladder:

| Mode | Description | Framework vs CMS orientation |
|---|---|---|
| Full CMS | Coupled front-end and back-end; theme-driven | CMS |
| Decoupled | CMS back-end + custom Razor / controller front-end | Leaning framework-first |
| Headless | Pure back-end; content via GraphQL and REST | Framework with CMS data |

> 📚 [Orchard Core Docs — Create a Decoupled CMS site](https://docs.orchardcore.net/en/main/guides/decoupled-cms/).

Beyond "headless" is a fourth mode the official docs cover less prominently: **framework-only application**, with no CMS modules enabled at all. That is Orchard Core as a pure multi-tenant application framework.

### Multi-tenancy as a framework feature

Orchard Core's multi-tenancy is load-bearing for both identities but particularly for the framework case. A single deployment can host many tenants, each with:

- Isolated database (or shared database with table-prefix separation)
- Independent enabled feature set
- Separate theme
- Distinct user store
- Independent shell configuration

Multi-tenancy is architected into the shell and module system, not bolted on. For comparison, Umbraco's multi-site support is not equivalent — multiple sites share one installation's schema and backoffice. Multi-tenancy is the framework feature that attracts framework-first deployments.

> 📚 [Code Maze — Multitenancy in .NET With Orchard Core](https://code-maze.com/dotnet-multitenancy-with-orchard-core/); [GitHub Discussion — horizontal scaling](https://github.com/OrchardCMS/OrchardCore/discussions/15664).

### Marketing language vs project language

The project's own language consistently keeps the dual framing:

> 📄 [orchardcore.net](https://orchardcore.net): *"ASP.NET open-source, modular and multi-tenant application framework and CMS."*

Third-party framing usually collapses to CMS. Comparison articles name it alongside Umbraco and Kentico; Wappalyzer and W3Techs categorise it as a CMS; aggregators like Enlyft place it under Web Content Management. The framework product is structurally invisible to tools that detect installed technology.

---

## Why this matters — four consequences

### 1. Competitive set shifts

If Orchard Core is *just* a CMS, its competitors are Umbraco, Kentico, Sitefinity, DNN, Piranha, Squidex — treated as peers in [`../competitive/dotnet-cms-landscape.md`](../competitive/dotnet-cms-landscape.md).

If Orchard Core is also an application framework, additional relevant peers appear:

| Framework-layer peer | Why it's a peer |
|---|---|
| **ABP Framework** | Opinionated .NET application framework, modular, multi-tenant, DDD/CQRS patterns, commercial tier available. The closest architectural analogue for framework-first deployments. [🔗 abp.io](https://abp.io/) |
| **DotVVM** | .NET application framework for modular MVVM web apps | Less of a tenant-platform, more of a UI framework |
| **Sitefinity (framework mode)** | Progress positions Sitefinity as a DXP framework, not just a CMS | Commercial, proprietary |
| **Umbraco UI Builder** | Umbraco's paid add-on (Agency License €3,600/year per Umbraco pricing) for custom applications inside Umbraco | Evidence of framework-case demand even in Umbraco's commercial strategy |

Evaluations that compare Orchard Core only to CMS products miss the framework case. Evaluations that compare it only to frameworks miss the CMS case. Neither view is complete.

### 2. Hiring and skills

A developer hired for "Orchard Core CMS work" may not be useful for framework-mode deployments. Content-modeling skills (parts, fields, recipes, Liquid templates) and framework-mode skills (YesSql, shell management, module infrastructure, multi-tenant DI) are overlapping but not identical. The dual identity inflates the surface area a developer has to learn.

This compounds [the known onboarding friction signal](./adoption-and-vitality.md) — the official community survey acknowledging learning curve as a problem. It is harder to be expert in two products than in one.

> 📄 [GitHub Discussion #18330 — Survey results: Improving the Orchard Core starting experience](https://github.com/orgs/OrchardCMS/discussions/18330).

### 3. RFP category and procurement framing

Enterprise procurement processes typically assign a product to one RFP category. A CMS RFP uses criteria the framework case does not exercise (editor UX, WYSIWYG experience, asset workflow). A development-framework RFP uses criteria the CMS case does not exercise (multi-tenant primitives, modularity, hostable with any front end).

Orchard Core evaluated under only one category's criteria loses unfairly. This is a structural disadvantage in procurement processes designed for a simpler market.

### 4. Analyst and category-research visibility

Composable DXP evaluations (Gartner, Forrester) require vendor scale, commercial support, and dedicated SaaS operation. Orchard Core's framework product is invisible to these frames because the frame is "DXP vendor"; the CMS product is borderline at best. See [`../trends/composable-dxp-position.md`](../trends/composable-dxp-position.md) for the detailed market-positioning picture.

---

## Comparison matrix

Where do comparable .NET-ecosystem products sit on the CMS / framework axis?

| Product | CMS product | Framework product | Notes |
|---|---|---|---|
| **Orchard Core** | Yes (primary) | Yes (explicit) | Dual-product by design |
| Umbraco | Yes | No (UI Builder is an extension pattern, not an independent framework) | Pure CMS with paid extensibility |
| Kentico Xperience | Yes (DXP framing) | No | Pure commercial DXP |
| Sitefinity | Yes (DXP framing) | No (despite marketing) | DXP commercial product |
| DNN Platform | Yes | No | Legacy CMS on ASP.NET Web Forms |
| Piranha CMS | Yes | No (embeddable into frameworks) | Lightweight CMS library |
| Squidex | Yes (headless only) | No | Headless CMS with MongoDB dependency |
| **ABP Framework** | No (CMS Kit is a basic extension) | Yes (primary) | Mirror image of Orchard Core — pure framework with CMS bolt-on |
| Cofoundry | Yes | Partial | Code-first CMS with framework sensibility |

> 📚 Sources: vendor product pages and GitHub repositories as linked in [`../competitive/dotnet-cms-landscape.md`](../competitive/dotnet-cms-landscape.md).

ABP Framework is the closest structural analogue — and the symmetry is illuminating. ABP is framework-first with a CMS Kit. Orchard Core is CMS-prominent with a framework underneath. A buyer comparing them would need to decide whether they want content management as the centre of gravity with application capability accessible, or application capability as the centre of gravity with basic content publishing accessible.

---

## What framework-mode deployments look like

Evidence for framework-mode usage is harder to collect than CMS usage — these deployments don't show up in Wappalyzer fingerprints because there's no CMS-specific markup to detect. Some signals:

- **DotNest's "thousands of tenants"** — Lombiq's Hosting Suite is positioned for multi-tenant SaaS platforms, which is framework-mode territory even when CMS modules are enabled per tenant
- **Internal developer platforms** — the adjacent-directions research identified Orchard Core as a plausible choice for teams building IDPs (internal developer platforms), but no named public case study was found
- **Line-of-business applications** — GitHub discussions reference "application framework" deployments, typically line-of-business apps that use Orchard's modularity and multi-tenancy rather than its content publishing
- **B2B SaaS foundations** — multi-tenant isolation makes Orchard Core a plausible base for B2B SaaS products; specific named examples are not public

> 📚 [Orchard Core Docs — Create a Modular ASP.NET Core application](https://docs.orchardcore.net/en/main/guides/create-modular-application-mvc/).

The **absence of case studies** in this space is itself a data point. Framework-mode deployments are often internal tools or commercial SaaS products whose operators have no incentive to publicise their choice of framework.

---

## Gaps

- **The actual split** between CMS-site deployments and framework-mode deployments — no measurement exists. Estimation would require a community survey or telemetry the project does not operate.
- **Framework-mode case studies** — named public deployments that are explicitly using Orchard Core in pure framework mode are not visible. The absence is consistent with framework-mode being internal / behind-the-scenes.
- **Community size for each product** — Discord channel mix, forum tag mix, and issue-label analysis could give a rough split between CMS-concerned and framework-concerned contributors, but has not been done.
- **NuGet download split** — downloads of `OrchardCore.Application.Mvc.Targets` vs `OrchardCore.Application.Cms.Targets` would give the cleanest quantitative signal. Not queried in this research.
- **Marketing positioning** — whether the project should embrace dual-product framing externally (analyst outreach, procurement materials) is a strategy question this research does not address.

---

## Source incentives

| Source | Incentive | How to read |
|---|---|---|
| OrchardCMS/OrchardCore README | Project self-description | Accurate on architecture and product split; the clearest statement of dual identity |
| orchardcore.net marketing | Project self-description | Consistent dual framing; less prominent than product comparisons |
| Third-party comparisons | Almost always frame Orchard Core as CMS | Collapses the framework product out of the comparison |
| Aggregator trackers (Wappalyzer, W3Techs, Enlyft) | Detection-based; categorical | Categorise as CMS because that's what fingerprints detect |
| DotNest / Lombiq | Operates both CMS sites and multi-tenant framework deployments | Treats the product as what it is |
| ABP Framework comparisons | Another OSS .NET framework | Useful for framework-mode comparison |
| GitHub README, NuGet packages | No agenda | Primary source for architectural claims |

---

## Related

- [`adoption-and-vitality.md`](./adoption-and-vitality.md) — adoption numbers look very different once framework-mode is accounted for
- [`lombiq-and-ecosystem-economics.md`](./lombiq-and-ecosystem-economics.md) — DotNest / Hosting Suite / framework-mode offerings
- [`../competitive/dotnet-cms-landscape.md`](../competitive/dotnet-cms-landscape.md) — the CMS peer set (partial competitive picture)
- [`../trends/composable-dxp-position.md`](../trends/composable-dxp-position.md) — why neither the CMS nor the framework product fits the "composable DXP" category cleanly
