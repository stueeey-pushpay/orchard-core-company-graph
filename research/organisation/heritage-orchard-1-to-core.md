---
description: Research on the lineage from Orchard 1.x to Orchard Core — origins at Microsoft and the Outercurve Foundation, the long rewrite, what carried over architecturally, where the community went, and the unexpected 1.x resurgence in 2025–2026
tags: [research, organisation, heritage, history, orchardcore, orchard-1x]
audience: { human: 50, agent: 50 }
purpose: { research: 80, reference: 20 }
---

# Heritage: Orchard 1.x → Orchard Core

Research for readers who need to understand **where Orchard Core came from**, what carried over architecturally, and why parts of the current shape still reflect decisions made in 2009. The transition from Orchard 1.x to Orchard Core was long, incomplete, and partly reversible — 1.x is not dead.

## Context

Two repositories exist today under the OrchardCMS organisation:

- [`github.com/OrchardCMS/Orchard`](https://github.com/OrchardCMS/Orchard) — the original Orchard (1.x), ASP.NET MVC era
- [`github.com/OrchardCMS/OrchardCore`](https://github.com/OrchardCMS/OrchardCore) — the rewrite, ASP.NET Core era

They are separate codebases, not branches of one another. Both are under active development — 1.11 shipped in January 2026 after a six-year release gap. The common story of "1.x was replaced by Orchard Core in 2021" is a simplification that misses how the transition actually happened and what it left behind.

This document covers the chronology, the key people, the architectural carry-over, the community drift, and the gaps.

---

## Chronology

| Date | Event | Source |
|------|-------|--------|
| ~2008 | **Oxite** released by Microsoft (powered Channel 9 and MIX conference sites). Erik Porter and Nathan Heskew from the Oxite team later joined Orchard. | [📚 Wikipedia — Orchard Project](https://en.wikipedia.org/wiki/Orchard_Project); [heskew.dev](https://heskew.dev/) |
| September 2009 | **Outercurve Foundation** founded (initially "CodePlex Foundation"); Orchard was a founding gallery project. Microsoft sponsored full-time development. | [📚 Microsoft Learn — Outercurve announcement](https://learn.microsoft.com/en-us/archive/blogs/somasegar/outercurve-foundation-partnering-with-the-open-source-community); [CMSWire](https://www.cmswire.com/cms/web-cms/codeplex-foundation-takes-orchard-web-cms-under-its-wing-006246.php) |
| March 2010 | **Orchard first beta** shipped | Multiple third-party sources; primary source for exact date not recovered in this research |
| January 2011 | **Orchard 1.0** released alongside ASP.NET MVC 3, IIS Express, SQL CE 4, WebMatrix — positioned as part of Microsoft's web platform push | [📚 ScottGu blog — Announcing release of ASP.NET MVC 3, IIS Express, SQL CE 4, Orchard, WebMatrix](https://weblogs.asp.net/scottgu/announcing-release-of-asp-net-mvc-3-iis-express-sql-ce-4-web-farm-framework-orchard-webmatrix) |
| September 2011 | **Community governance established**: elected five-member steering committee, Microsoft holds only 2/5 seats, Bertrand Le Roy holds "Benevolent Dictator" veto (states he never used it), weekly public meetings | [📄 Bertrand Le Roy — About Orchard Governance and Microsoft, Jan 2012](https://weblogs.asp.net/bleroy/about-orchard-governance-and-microsoft) |
| October 2011 | `OrchardCMS/OrchardDoc` GitHub repository created (docs for 1.x) | [📄 GitHub API for OrchardDoc](https://api.github.com/repos/OrchardCMS/OrchardDoc) |
| November 2014 | `OrchardCMS/OrchardCore` repository created — the start of the rewrite | [📄 GitHub API for OrchardCore](https://api.github.com/repos/OrchardCMS/OrchardCore) |
| November 2014 | **Orchard 1.x joins .NET Foundation** (migrated from Outercurve) | [📚 .NET Foundation 2014 governance announcement](https://old.dotnetfoundation.org/blog/2014/11/12/announcing-new-governance-model-and-project-contributions-to-the-net-foundation) |
| April 2015 | **Orchard 1.x migrated from CodePlex to GitHub** | [📄 GitHub API — created_at: 2015-04-13](https://api.github.com/repos/OrchardCMS/Orchard) |
| October 2015 | **Harvest 2015 keynote**: Le Roy / Ros / Mayne publicly present "The CMS of the future" — the vNext vision (internally called "Orchard 2" or "Brochard") | [📚 SlideShare keynote](https://www.slideshare.net/BertrandLeRoy/orchard-harvest-keynote-2015-the-cms-of-the-future) |
| April 2017 | **Orchard 1.10.2** released (last 1.10.x release for 8 years) | [📄 GitHub releases](https://github.com/OrchardCMS/Orchard/releases) |
| November 2017 | **Orchard Core Beta 1** announced on .NET Blog (1,500 commits, 297,000 LOC, 127 projects; ~2 years of development at that point; performance claim "~20× faster" than 1.x) | [📚 .NET Blog — Orchard Core Beta Announcement](https://devblogs.microsoft.com/dotnet/orchard-core-beta-annoucement/) |
| June 2018 | Orchard Core Beta 1 and Beta 2 formally tagged on GitHub | [📄 GitHub releases](https://github.com/OrchardCMS/OrchardCore/releases) |
| March 2019 | **Orchard 1.10.3** released (last 1.x release before the long gap) | GitHub releases |
| April 2019 | **Orchard Core Beta 3** (GraphQL, social auth, headless CMS support, ASP.NET Core 2.2, taxonomies) | GitHub releases |
| June 2020 | **Orchard Core RC2** released (localization, sitemaps, enhanced Azure) | [📚 .NET Blog — RC2 announcement](https://devblogs.microsoft.com/dotnet/orchard-core-release-candidate-2-now-available/) |
| **July 2021** | **Orchard Core 1.0.0 GA** — six and a half years after repository creation, four years after Beta 1 | [📚 Orchard Dojo — 1.0 release](https://orcharddojo.net/blog/orchard-core-1-0-release-this-week-in-orchard-27-07-2021) |
| September 2024 | **Orchard Core 2.0.0** released — System.Text.Json pivot, breaking changes | [📚 Orchard Core 2.0.0 release notes](https://docs.orchardcore.net/en/main/releases/2.0.0/) |
| **October 2025** | **Orchard 1.10.4** tagged after 6.5 years. Release notes: "last release from the `1.10.x` branch" | [📄 GitHub release 1.10.4](https://github.com/OrchardCMS/Orchard/releases/tag/1.10.4) |
| **January 2026** | **Orchard 1.11** released. Release notes: "It's been almost 10 years since the release of Orchard 1.10… A big thank you to our 100+ contributors producing more than 650 changes." Runs on .NET Framework 4.8. | [📚 Orchard Dojo — Orchard 1.11 release](https://orcharddojo.net/blog/orchard-1-11-release-use-slnx-solution-file-format-this-week-in-orchard-16-01-2026) |

The surprising finding: **Orchard 1.x is not dead.** After a six-year pause, the 1.x branch shipped two releases in quick succession targeting .NET Framework 4.8. The 1.11 release notes credit 100+ contributors and 650+ changes since 1.10 — a meaningful revival, not a courtesy patch.

> 📄 `gh api repos/OrchardCMS/Orchard` — snapshot: stars 2,412, forks 1,391, last push 2026-04-18, not archived.

## Key people

| Name | Role in 1.x | Where they went | Current state |
|------|-----|-----|-----|
| **Sébastien Ros** | Top 1.x contributor (~1,567 commits per the GitHub-migrated repo, which starts in April 2015 and does not include the 2009–2015 CodePlex era); led Orchard Core development as Microsoft employee | Remained at Microsoft on Aspire team (per his GitHub profile); maintains YesSql, Jint, Fluid, Esprima, Parlot as personal OSS projects | Active at Microsoft; active Orchard Core committer |
| **Bertrand Le Roy** | Co-founder; Benevolent Dictator (two terms, veto never used); steering committee; 101 commits to 1.x; originator of Nwazet Commerce → OrchardCore.Commerce | Left Microsoft ~May 2019 (inferred); last Orchard-related blog post was Harvest 2017; blog active but topics shifted to retro algorithms and C# | Independent; author of early OrchardCore.Commerce code (109 commits to that repo); occasional appearance in Orchard issue discussions |
| **Nathan Heskew** | 828 commits to 1.x (second-highest); architected admin UI and UI composition engine; Oxite origin | Left Microsoft ~2012; ran Microsoft Learn rendering layer; now independent consultant ([heskew.dev](https://heskew.dev/)) | Independent consultancy |
| **Sipke Schoorstra** | 58 commits; co-founder; steering committee member; led IDeliverable's Orchard work | Extracted Orchard Core's Workflows module into **Elsa Workflows** as a standalone project | Active on Elsa Workflows; Elsa remains integrated with Orchard Core as of early 2025 |
| **Piotr Szmyd** | 69 commits to 1.x; steering committee member | Died 22 June 2021 [📄 [GitHub issue #8484](https://github.com/OrchardCMS/Orchard/issues/8484)] | — |
| **Jean-Thierry Kéchichian** | 773 commits to Orchard Core; freelance developer, France | Deceased (date not confirmed in this research) | **Named community award** at Harvest 2025 |
| **Antoine Griffard (agriffard)** | Microsoft MVP, France | Continued into Orchard Core — lifetime #1 committer to Core | Active, independent |
| **Zoltán Lehóczky (Piedone)** | Co-founded Lombiq in the 1.x era | Grew Lombiq to become Orchard Core's dominant commercial contributor | Active CEO, Lombiq |

> 📚 Sources: [Wikipedia — Orchard Project](https://en.wikipedia.org/wiki/Orchard_Project); [Le Roy's governance blog](https://weblogs.asp.net/bleroy/about-orchard-governance-and-microsoft); [Microsoft Learn — Sébastien Ros on Orchard 2](https://learn.microsoft.com/en-us/shows/on-dotnet/sbastien-ros-orchard-2); [Sipke Schoorstra on Elsa 3.0](https://sipkeschoorstra.medium.com/elsa-3-0-2b341e7cbfa7).

The table conflates "contribution count" with "role" — two different signals. Le Roy's architectural authority in the 1.x era was larger than his commit count implies; that's a pattern for founder-architects.

## Architecture carry-over

| Concept | Orchard 1.x | Orchard Core | Notes |
|---|---|---|---|
| Content Parts | Core abstraction (`ContentPart`) | Retained; same conceptual model | [🔗 Migration guide confirms most 1.x parts have equivalents](https://orcharddojo.net/blog/how-to-migrate-an-orchard-1-application-to-orchard-core) |
| Content Types / Fields | Present (BooleanField, NumericField, etc.) | Retained with direct equivalents | Concept preserved; data schema differs |
| Module pattern | Present (DLLs deployed to `/Modules`) | Retained (modules distributed as NuGet packages) | Delivery mechanism changed; pattern preserved |
| Recipe system | XML format | JSON format | Format breaking change; concept preserved |
| Display management / Shapes | Present | Retained; improved | Core design pattern preserved |
| Multi-tenancy | Present | Elevated to core framework feature | Described as improved and more central in Core |
| Workflows | Present in 1.x | Ported and improved in Core | Sipke Schoorstra later extracted into standalone [Elsa Workflows](https://sipkeschoorstra.medium.com/elsa-3-0-2b341e7cbfa7) |
| Audit Trail | Present | Ported and improved | [🔗 Migration guide](https://orcharddojo.net/blog/how-to-migrate-an-orchard-1-application-to-orchard-core) |
| Admin UI | WebForms-era, ASP.NET MVC | **Rebuilt** (Razor Pages, Vue.js components) | Not a port |
| Database layer | **NHibernate** ORM, relational | **YesSql** document abstraction (JSON documents in relational DB) | Complete replacement |
| ASP.NET MVC (classic) | Foundation | **Dropped**; ASP.NET Core only | .NET Framework binaries only in 1.x; 1.11 still targets .NET Framework 4.8 |
| Liquid templates | Not present | **Added** | New in Orchard Core |
| GraphQL API | Not present | **Added** (Beta 3, 2019) | New in Orchard Core |
| NuGet module distribution | Not present (file-system deployment) | **Added** | Architectural change |

The kept ideas — parts, fields, recipes, shapes, multi-tenancy, workflows, audit trail — are the conceptual durability of Orchard. They were good enough that a full rewrite preserved them. The replaced pieces — ORM (NHibernate → YesSql), admin UI, runtime (ASP.NET MVC → ASP.NET Core) — were the pieces Ros judged incapable of carrying Orchard into the next decade.

## Community drift

**No formal end-of-life announcement for 1.x was found.** There is no documented moment where the project declared 1.x deprecated or unsupported. The transition was implicit: 1.10.3 (March 2019) was the last 1.x release for six and a half years; Orchard Core 1.0 arrived in July 2021.

**No automated migration path exists.** The Orchard Dojo migration guide (published June 2023) explicitly states migration is not automated because data schema, modules, themes, and recipe format all differ. Custom code requires reimplementation.

> 📚 [Orchard Dojo — Migrate an Orchard 1 application to Orchard Core](https://orcharddojo.net/blog/how-to-migrate-an-orchard-1-application-to-orchard-core).

**Community confusion was documented** in a June 2020 GitHub issue where users on Orchard 1.10.2 were unsure whether they needed to upgrade to Orchard Core and confused about the relationship between the two products.

> 📄 [GitHub issue #6519 on OrchardCore](https://github.com/OrchardCMS/OrchardCore/issues/6519).

**No mass exodus to competing CMSs is documented.** Searches for Orchard 1.x users moving to Umbraco, DotNetNuke, Sitefinity, or Kentico return general comparison articles and migration services, not community testimony of a coordinated move. The most likely explanation is that fragmentation happened quietly at the individual agency / project level.

**The 1.11 revival suggests a reason for the silence.** A substantial share of the 1.x community did not leave — they stayed on .NET Framework 4.8, kept their sites running, and have now shipped a 1.11 release with 110 contributors. Many of those contributors appear to be organisations with investment in .NET Framework infrastructure (Windows-era hosting, old tooling, integrations that cannot move to .NET Core). For them, .NET Framework → .NET Core is not a technical migration, it is an infrastructure replacement, and the rational choice has been to maintain 1.x.

**Lombiq is the most visible community continuity thread.** They appear as a top-three contributor group on 1.x (~458 commits under "LombiqTechnologies"), they maintain the OrchardDojo hub, they published the migration guide, and they run DotNest — the SaaS that hosts the upgraded community on Core. They are the bridge between 1.x and Core as a commercial entity.

## Documentation lineage

The [`OrchardCMS/OrchardDoc`](https://github.com/OrchardCMS/OrchardDoc) repository (created October 2011) holds the 1.x documentation. Its description explicitly differentiates: *"Documentation for Orchard 1.x (not Orchard Core, for that see https://docs.orchardcore.net/)"*.

It is **not archived**. Last push: 13 January 2026 — the same day as the 1.11 release, indicating coordinated documentation updates. The 1.x docs are served at [docs.orchardproject.net](https://docs.orchardproject.net/) and mirrored under [docs.orchardcore.net/projects/O1/](https://docs.orchardcore.net/projects/O1/).

The 1.x documentation lives alongside the 1.x codebase; neither is frozen, both are deprioritized relative to Core.

## What a reader should take from this

1. **The rewrite was long and incomplete.** Six and a half years from repository creation to 1.0 GA. Four years between Beta 1 and GA. This is far slower than typical open-source rewrites.
2. **Conceptual continuity is high, technical continuity is low.** A developer with 1.x knowledge will recognise the part/field/shape/recipe model immediately; the admin UI, ORM, and runtime are entirely new.
3. **The 1.x community did not fully migrate.** The 1.11 release with 110 contributors shows a living codebase. Readers who assume "Orchard 1.x is legacy" should check assumptions about any specific deployment.
4. **Microsoft's role diminished over the rewrite period.** The Beta 1 announcement (2017) framed Ros as working on Orchard Core at Microsoft full-time. By the Orchard Core era his Microsoft focus shifted to ASP.NET performance and later Aspire (visible in his current GitHub profile and blog activity, though the exact pivot date is not precisely documented). Orchard Core is still a .NET Foundation project, but its Microsoft link is lighter than it was in the 1.x Outercurve era.
5. **Le Roy's role receded.** The co-founder who held the Benevolent Dictator veto in 2012 has been functionally absent from Orchard Core discussions since Harvest 2017. He wrote early OrchardCore.Commerce code and transferred stewardship to Lombiq in 2022.

---

## Gaps

- **CodePlex era history (2009–2015)** is not fully reachable from the current GitHub repo. The 1.x GitHub repo was created April 2015 via CodePlex migration; earlier development history lives in CodePlex archives which are partially recoverable via the Wayback Machine or CodePlex exports.
- **Microsoft staffing history** — when Microsoft stopped assigning full-time engineers to Orchard is not documented. Ros's role shift can be traced, but there may have been other Microsoft engineers whose reassignment is invisible.
- **Exact Harvest conference continuity** — Harvest 2015 and Harvest 2017 are documented. Whether Harvest ran every year through the 2018–2020 pre-GA period is not established.
- **Steering committee membership roster** — Le Roy's 2012 post references five members with Microsoft holding two seats. Only four members are recoverable by name (Le Roy, Kunstler, Szmyd, Schoorstra). The full list is not findable in primary sources.
- **Bertrand Le Roy's departure date from Microsoft** — inferred from indirect signals (contactout.com, absence from Microsoft blogs). Not self-announced publicly.
- **OrchardCoreContrib origin timeline** — when the satellite community organisation spun up is not documented.
- **Orchard 1.x's current deployments** — the 110-contributor 1.11 release implies active user base. What those deployments look like (size, industry, geography) is not in any consulted source.

---

## Source incentives

| Source | Incentive | How to read |
|---|---|---|
| .NET Blog posts by Sébastien Ros (Beta 1, RC2) | Microsoft developer blog promoting a Microsoft-adjacent project | Factual on version numbers and dates; performance claims ("20× faster") are marketing figures not benchmarks |
| Bertrand Le Roy's 2012 governance blog | Written by the Benevolent Dictator about his own project | Credible on election mechanics; "most open Microsoft OSS project" is self-assessed |
| Lombiq's migration guide | Company selling migration services | Directionally honest; commercial motivation |
| Wikipedia Orchard Project article | Flagged as stub; "current version" was 1.10.3 (2019), stale | Not a reliable primary source; useful only as search starting point |
| Microsoft MIX11 news | Microsoft marketing | Factual on launch context |
| Third-party comparison and tutorial blogs | Varied affiliations | Use as leads; verify against repo |
| GitHub API (both repos) | No agenda | Primary source; ground truth |

---

## Related

- [`governance-and-stewardship.md`](./governance-and-stewardship.md) — the current governance model, which evolved from 1.x's steering committee
- [`lombiq-and-ecosystem-economics.md`](./lombiq-and-ecosystem-economics.md) — the bridge organisation that continues from 1.x into Core
- [`framework-vs-cms-identity.md`](./framework-vs-cms-identity.md) — the "framework + CMS" dual identity that Core retained from 1.x
- [`../trends/commerce-content-convergence.md`](../trends/commerce-content-convergence.md) — OrchardCore.Commerce, which descends directly from 1.x's Nwazet Commerce
