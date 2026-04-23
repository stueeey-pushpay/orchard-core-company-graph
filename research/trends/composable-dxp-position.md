---
description: Research on the composable DXP market category — what it means, how analysts frame it, MACH Alliance certification criteria, and how Orchard Core's architecture and positioning fit or don't fit the category's demands
tags: [research, trends, composable-dxp, dxp, mach-alliance, orchardcore]
audience: { human: 40, agent: 60 }
purpose: { research: 85, reference: 15 }
---

# Composable DXP Position

Research for readers asking **"does Orchard Core fit the composable DXP market?"** The honest answer is that it fits the architectural criteria well and fails the commercial criteria structurally. That gap is the whole story.

## Context

Three terminology phases shape this market: headless CMS → composable DXP → "Content OS" / "agentic DXP." Each phase repositions the category upward in the enterprise buying cycle. Gartner and Forrester have absorbed composability as a **mandatory evaluation criterion** rather than a differentiator; MACH Alliance (the category's vendor consortium) serves as the de-facto certification body.

The question isn't whether Orchard Core is architecturally composable — it is, by design. The question is whether its delivery model (open-source, self-hosted, no first-party SaaS) permits entry into the market frame that uses "composable DXP" as a procurement category.

---

## What "composable DXP" means and how the category emerged

### The terminology shift

"Headless CMS" (content-delivery decoupled from presentation) became viable around 2014–2018 as API-first CMSes proliferated. By 2020–2022 vendors began rebranding upward: "composable DXP" extended modularity from the rendering layer to the entire digital experience stack — analytics, personalization, search, commerce, and content. Gartner listed composable application architecture as a top strategic technology trend in 2022.

> 📚 [Agility CMS — DXP, MACH, and Composable explained](https://agilitycms.com/blog/dxp-composable-and-mach-explained).

Sanity coined "Content OS" as its own variant; Contentful states it considers composable "the evolution of headless architecture into a more complete solution."

> 📚 [Sanity — Composable DXP](https://www.sanity.io/composable-dxp); [Contentful — What is Composable DXP](https://www.contentful.com/blog/what-is-composable-dxp/).

### The independent analyst view

Independent analyst DXP.WTF identifies the shift as a strategic land-grab for the larger DXP market. Vendors no longer compete with $35/month CMS tools but position against Adobe Experience Manager and Sitecore, justifying pricing from $60,000 to over $500,000 annually. DXP.WTF also notes vendors positioning as "composable" while retaining closed-source proprietary architectures that contradict the claim.

> 🔗 [DXP.WTF — Composable Content Platforms 2023](https://dxpwtf.substack.com/p/composable-content-platforms-2023).

### Gartner's formal definition

Composable DXP requires "a composable architecture for modular and API-first approaches, with a set (or sets) of discrete, task-oriented and independently deployable packaged business capabilities (PBCs)."

> 📚 [MACH Alliance — Composable comes of age in the Gartner DXP MQ](https://machalliance.org/insights-hub/composable-comes-of-age-in-the-gartner-dxp-magic-quadrant).

---

## Market size — what the sources say

**Caution**: Market-size figures for headless CMS and composable DXP come from commercial research firms whose methodology is not peer-reviewed. 2025 baseline estimates vary by a factor of four depending on how they scope the market. Read as directional; do not cite specific numbers without the source.

| Source | 2025 baseline | Endpoint | CAGR |
|--------|----|----|----|
| Grand View Research | $1.75B | $6.23B (2033) | 17.5% |
| Market Research Future | $3.94B | $22.28B (2034) | 21.4% |
| Business Research Insights | $0.86B (2024) | $4.59B (2033) | 20.5% |
| Future Market Insights | $973.8M | $7.11B (2035) | 22.6% |
| Strategic Revenue Insights | — | $3.5B (2033) | 18.2% |
| SkyQuest | $3.26B (2024) | $12.45B (2032) | 21.4% |

> 📚 Sources: [Grand View Research](https://www.grandviewresearch.com/industry-analysis/headless-content-management-system-software-market-report), [Market Research Future](https://www.marketresearchfuture.com/reports/headless-cms-software-market-34090), [Business Research Insights](https://www.businessresearchinsights.com/market-reports/headless-cms-software-market-109193), [Future Market Insights](https://www.futuremarketinsights.com/reports/headless-cms-software-market).

**CAGR estimates cluster in the 17–22% range across sources — that agreement is more reliable than any individual point estimate.**

**DXP market (broader category)**: Gartner reported the DXP market grew 14.9% to $3.7B in 2022; projects growth to $5.9B by 2028. Future Market Insights projects $15.2B by 2026 for a wider DXP definition. Scope disagreements drive the gap.

### Analyst framings — Gartner 2025 DXP Magic Quadrant

Gartner made two structural changes in the 2025 report:
- **Eliminated** vendors with only DXP-adjacent functionality
- **Expanded** to include pure headless/composable vendors previously excluded for lacking CDP or analytics

Composable architecture is now a mandatory evaluation criterion. The widely-cited Gartner projection — by 2026, at least 70% of organisations will be mandated to acquire composable DXP technology (up from 50% in 2023) — originates in Gartner's "Predicts 2024: Composable DXP" research. The figure is re-cited across MACH Alliance and vendor commentary on the 2025 MQ.

> 📚 [MACH Alliance — Composable comes of age in the Gartner DXP MQ](https://machalliance.org/insights-hub/composable-comes-of-age-in-the-gartner-dxp-magic-quadrant); [CMS Critic — Gartner DXP MQ 2025 analysis](https://cmscritic.com/some-thoughts-on-the-gartner-digital-experience-platforms-dxp-magic-quadrant-for-2025); [Mark Demeny — Gartner DXP MQ 2025](https://markdemeny.com/2025/05/some-thoughts-on-the-gartner-digital-experience-platforms-dxp-magic-quadrant-for-2025/).

### Analyst framings — Forrester Wave Q4 2025

Forrester evaluated nine vendors (down from thirteen in the 2023 Wave). The primary frame shifted from composability as differentiator to **agentic orchestration** — embedding AI agents across content, data, and workflows. Composability is the floor, not the ceiling.

- **Leaders**: Optimizely, Adobe, Salesforce, Sitecore
- **Strong Performers**: Contentstack, Acquia
- **Contenders**: HCLSoftware, Liferay, Progress

> 📚 [Forrester DXP Wave Q4 2025 announcement](https://www.forrester.com/blogs/announcing-the-forrester-wave-digital-experience-platforms-q4-2025/); [CMS Critic — Forrester DXP Wave 2025](https://cmscritic.com/forrester-dxp-wave-2025-welcome-to-the-agent-hunger-games-are-the-odds-in-your-favor).

---

## What the category expects from platforms

Combining Gartner's PBC framework, MACH Alliance criteria, and market practice, the composable DXP category requires:

| Expectation | What it means |
|---|---|
| **API-first** | Full administrative *and* delivery capabilities via APIs. Not just read — creation, workflow, governance too. |
| **Microservices / modular** | Independently deployable capabilities. Formalised as Packaged Business Capabilities (PBCs). |
| **Cloud-native SaaS** | Multi-tenant, elastic scaling, automatic updates, metered/usage-based licensing. MACH explicitly rejects "managed hosting" (single-tenant, versioned) and self-hosted. |
| **Headless content delivery** | Decoupled front-end; content served to any channel. |
| **Edge delivery** | Content served from network edge, not single origin. CDN as first-class infrastructure. |
| **Best-of-breed integration** | Open APIs + webhooks; interoperability with CDPs, DAMs, personalization, commerce. |
| **First-party SaaS** | Vendors are expected to own and operate their own managed service. Third-party hosting typically invisible to buyers. |

> 📚 [MACH Tech Check — Prerequisites for Vendors](https://machalliance.org/insights-hub/the-mach-tech-check--prerequisites-for-vendors); [Talon.One — Packaged Business Capabilities definition](https://www.talon.one/glossary/packaged-business-capabilities).

---

## Orchard Core — architecture-fit matrix

| Composable DXP expectation | Orchard Core state | Evidence | Confidence |
|----------------------------|--------------------|----------|-----------|
| API-first (full admin + delivery) | **Partial fit** — GraphQL and REST for content delivery; content management REST API added in recent releases; OAuth2/JWT auth; admin API coverage narrower than category leaders | [Orchard Core GraphQL docs](https://docs.orchardcore.net/fr/latest/docs/reference/modules/Apis.GraphQL/) | High (delivery); Medium (admin completeness) |
| Headless content delivery | **First-class fit** — Headless mode is supported deployment configuration; dedicated starter recipe | [Decoupled/Headless guide](https://docs.orchardcore.net/en/main/guides/decoupled-cms/) | High |
| Modular / PBC architecture | **First-class fit** — every feature is a module; NuGet-distributed; per-tenant feature activation | [OrchardCMS/OrchardCore README](https://github.com/OrchardCMS/OrchardCore) | High |
| Multi-tenancy | **First-class fit** — native; per-tenant DB, theme, module, user isolation; Lombiq Hosting Suite runs thousands of tenants per deployment | [Lombiq Hosting Suite](https://dotnest.com/knowledge-base/topics/lombiq-hosting-suite); [DotNest](https://dotnest.com/) | High |
| Cloud-native vendor-operated SaaS | **Gap** — project is self-hosted by design; no first-party SaaS. DotNest fills the role but is third-party (Lombiq), not the project itself | [DotNest](https://dotnest.com/) | High |
| Multi-tenant SaaS (as MACH defines) | **Structural gap** — MACH requires software vendor itself to operate multi-tenant SaaS. Orchard Core as a project does not. MACH explicitly rejects self-hosted OSS equivalents | [MACH Tech Check](https://machalliance.org/insights-hub/the-mach-tech-check--prerequisites-for-vendors) | High |
| Edge delivery (native) | **Weak** — CDN configurable via Azure Blob / S3 / external CDNs; no native edge-compute or global edge network | [Orchard Core Media modules](https://docs.orchardcore.net/en/main/reference/modules/Media.Azure/) | Medium |
| Best-of-breed integration ecosystem | **Partial** — open APIs enable integration; no vendor-curated marketplace of certified integrations comparable to Contentful's App Marketplace | [OrchardCoreContrib](https://github.com/OrchardCoreContrib) | Medium |
| First-party SaaS pricing / metered | **Not present** — open-source licence; no subscription metering. DotNest charges separately | — | High |
| Formal PBCs (Gartner terminology) | **Architectural equivalent, not formally claimed** — Orchard modules map loosely to PBC concepts but are not marketed using Gartner's vocabulary | Project marketing | Medium |

### What Orchard Core calls itself

The homepage uses: "ASP.NET open-source, modular and multi-tenant application framework and CMS." It **does not use** the words composable, DXP, headless, or MACH in its marketing.

> 📚 [orchardcore.net](https://orchardcore.net/).

---

## The marketing-vs-architecture gap — three concrete gaps

**Architecturally, Orchard Core is on-trend** in the dimensions that can be implemented without SaaS infrastructure: modularity, multi-tenancy, API-first content delivery, headless mode, open-source extensibility, cloud deployment compatibility. These align with Gartner's PBC-oriented architecture definition.

**Structurally, three gaps block entry to the formal category:**

### Gap 1 — Cloud-native SaaS (MACH certification)

MACH Alliance certification requires the software vendor to operate a multi-tenant SaaS product. It explicitly rejects managed hosting and self-hosted equivalents. Orchard Core as a project does not operate such a service. DotNest approximates the role but is a third-party commercial entity, not a first-party offering. **Orchard Core cannot obtain MACH certification under current criteria** even though its architecture satisfies the microservices, API-first, and headless pillars.

### Gap 2 — Analyst positioning

Orchard Core does not appear in either the Gartner DXP Magic Quadrant or the Forrester Wave. Those reports require enterprise-scale reference customers, vendor support commitments, and commercial presence that open-source community projects typically cannot demonstrate without commercial backing. Umbraco appears in analyst discussions via Umbraco HQ's commercial vehicle; **Orchard Core has no equivalent commercial entity advocating for analyst inclusion.**

### Gap 3 — Ecosystem legibility

The composable DXP market increasingly requires demonstrable integrations in a formal marketplace (CDPs, DAMs, personalization, commerce). Contentful's App Marketplace, Storyblok's integration hub, Sanity's plugin ecosystem are used by buyers as proxies for ecosystem maturity. Orchard Core's module ecosystem exists but is **not surfaced as a vendor-curated marketplace** in the same commercial form.

---

## MACH Alliance deep-dive

**What it is**: Vendor consortium formed in June 2020 to promote Microservices, API-first, Cloud-native SaaS, Headless architecture. ~116 total members, 74 of which are certified ISVs (per the MACH members page). Founding/notable members: commercetools, Contentful, Contentstack, Amplience, AWS, Google Cloud, Accenture Song, Deloitte Digital, Publicis Sapient.

> 📚 [MACH Alliance members page](https://machalliance.org/members).

**Certification criteria** — vendors must demonstrate:

1. Full API access including administrative capabilities
2. Enterprise scale with reference customers
3. Data portability and reduced lock-in
4. Cloud-native multi-tenant SaaS delivery with automatic updates and metered/usage-based licensing
5. Microservices independence (independently deployable and scalable)
6. Ecosystem interoperability with other MACH vendors
7. Transparent roadmap

~50% of applicants are reported to fail.

> 📚 [MACH Tech Check](https://machalliance.org/insights-hub/the-mach-tech-check--prerequisites-for-vendors); [Apply Digital — MACH Certification explained](https://www.applydigital.com/insights/learn/the-mach-alliance-certification/).

**Critical requirement for Orchard Core**: criterion 4 is a hard gate. The tech check documentation explicitly states: *"any software requiring manual updates or installations is not MACH."* Self-hosted open-source CMSes structurally fail this criterion in practice — the tech check does not use the phrase "self-hosted" directly, but its cloud-native-SaaS and automatic-updates requirements exclude the category. **This is a delivery model and governance gap, not a capability gap.**

**Orchard Core's MACH relationship**: neither Orchard Core, nor Lombiq, nor DotNest appear in the MACH Alliance member directory.

**2025 update**: MACH Alliance launched an individual architect certification program in September 2025 — expanding from vendor to practitioner certification.

> 📚 [MACH Architect Certification — BusinessWire](https://www.businesswire.com/news/home/20250918161040/en/MACH-Alliance-Establishes-New-Certification-Program-for-Architects).

**Source incentive**: MACH Alliance's definition of "cloud-native" was shaped by its founding member base, which consists entirely of SaaS vendors and large SIs. The definition structurally excludes the open-source self-hosted category — which happens to be MACH's competitive alternative. This is a framing artefact worth noting, not an argument about architectural merit.

---

## Category leaders — brief profiles

| Vendor | Self-claim | Gartner 2025 | Forrester Q4 2025 | MACH Member | First-party SaaS |
|---|---|---|---|---|---|
| Contentful | Composable DXP | Visionary/mid-tier | Not in wave | Yes | Yes |
| Sanity | Content OS | Not in wave | Not in wave | Not confirmed | Yes |
| Storyblok | Composable DXP | Not in wave | Not in wave | Not confirmed | Yes |
| Sitecore XM Cloud | Composable DXP | Leader | Leader | Yes (founding) | Yes |
| Adobe AEM | DXP | Leader | Leader | Not a member | Yes |
| Optimizely | Composable DXP / DXP | Leader | Leader | Yes | Yes |
| Contentstack | Composable DXP | Visionary | Strong Performer | Yes | Yes |
| Acquia | Open DXP | Leader | Strong Performer | Yes | Yes |

> 📚 [Oshyn — Gartner MQ DXP 2025 Takeaways](https://www.oshyn.com/blog/2025-magic-quadrant-dxp); [CMS MAG — Gartner DXP MQ 2025](https://cmsmag.net/liferay/gartner-magic-quadrant-2025/).

**Notes**:
- Sanity and Storyblok are not in Gartner/Forrester reports at this time — positioned in a sub-category Gartner is beginning to absorb but have not crossed the full DXP evaluation threshold (CDP/analytics + personalization requirements).
- Contentful is repositioning up-market toward enterprise DXP and appeared at mid-tier in some 2025 Gartner analyses.

---

## Implications / open questions

- **Architectural fit without category membership is common for open-source projects.** Drupal (Acquia-backed) is in the MACH Alliance; Plone has explored it; Orchard Core has not.
- **Whether a commercial vehicle around Orchard Core could pursue MACH certification** (e.g. Lombiq applying via DotNest, which is multi-tenant SaaS on Azure) is not publicly addressed. The technical properties may satisfy MACH prerequisites; whether DotNest meets the "enterprise scale with reference customers" bar is the open question.
- **The term "composable DXP" is losing stability.** The 2025 Forrester frame has shifted to "agentic orchestration" — AI agents across content, data, and workflow. Orchard Core's AI story is ecosystem-dependent (see [`ai-in-cms.md`](./ai-in-cms.md)), which compounds the category-entry challenge.

---

## Gaps

- **The $4.38B / $20.93B market figure** cited in some sources could not be traced to a specific research firm. Multiple firms produce different 2025 baseline numbers. Headless CMS market in 2025 is somewhere in the $1B–$4B range depending on scope, with strong growth.
- **Orchard Core's actual enterprise customer base and penetration** — Enlyft reports 0.0% market share in Software Frameworks with 34% small business / 36% medium / 28% large enterprise among measured users. Methodology is opaque.
- **Whether any MACH pathway exists for open-source projects** — MACH has expanded to include "offerings within larger vendors" and added individual architect certification. Whether a path for community-operated OSS projects could emerge is unexplored.
- **DotNest's technical MACH compliance** — multi-tenant cloud-native SaaS on Azure using Lombiq's Hosting Suite. Technical properties may satisfy MACH prerequisites. Whether Lombiq has ever applied is unknown.
- **Orchard Commerce's composable commerce positioning** — see [`commerce-content-convergence.md`](./commerce-content-convergence.md).
- **Storyblok's 61% multiple-CMS claim** — self-commissioned survey of 1,300 CMS users weighted toward target market; "multiple CMSes" could reflect legacy migration states as readily as strategic intent.

---

## Source incentives

| Source | Incentive | How to read |
|---|---|---|
| MACH Alliance | Vendor consortium promoting SaaS architecture that benefits founding members | Definitions favour SaaS; OSS framing absent |
| Gartner / Forrester | Vendor fees for inclusion; advisory relationships | Category definitions shape vendor behaviour; serve those who can pay for enterprise analyst coverage |
| Storyblok State of CMS | Self-commissioned by a CMS vendor | Useful for direction only |
| Contentful / Sanity / Sitecore positioning | Direct marketing | "How they want to be seen"; not evidence of capability |
| DXP.WTF / CMSCritic / Mark Demeny | Independent analysts, small firms, no disclosed conflicts | More candid; less rigorous than Gartner/Forrester |
| Grand View / Market Research Future / Business Research Insights | Market research firms selling reports; methods not peer-reviewed | High variance in figures; consistent directional signal |

---

## Related

- [`ai-in-cms.md`](./ai-in-cms.md) — the agentic orchestration frame Forrester moved to in 2025
- [`commerce-content-convergence.md`](./commerce-content-convergence.md) — composable commerce, MACH's adjacent category
- [`../organisation/framework-vs-cms-identity.md`](../organisation/framework-vs-cms-identity.md) — why category-fit is doubly complicated by the framework/CMS dual identity
- [`../organisation/lombiq-and-ecosystem-economics.md`](../organisation/lombiq-and-ecosystem-economics.md) — DotNest as potential but unverified MACH candidate
- [`../competitive/dotnet-cms-landscape.md`](../competitive/dotnet-cms-landscape.md) — who else in the .NET CMS space competes for the DXP frame
