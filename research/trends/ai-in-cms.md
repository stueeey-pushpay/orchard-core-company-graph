---
description: Survey of AI features across the CMS market — categories, what each vendor actually ships versus announces, and where Orchard Core sits first-party versus ecosystem
tags: [research, trends, ai, cms, mcp, orchardcore]
audience: { human: 40, agent: 60 }
purpose: { research: 85, reference: 15 }
---

# AI in CMS

Research for readers needing to understand **what AI features CMS vendors actually ship** versus what they market, and where Orchard Core sits in the landscape. The short version: Orchard Core has no first-party end-user AI features. Its AI story is concentrated in one third-party module maintained by one individual.

## Context

The CMS AI space is heavily marketed. "AI-powered" and "agentic" appear in nearly every vendor's communications regardless of depth. "AI" can mean anything from a GPT API call in an admin toolbar to a deeply integrated agentic authoring workflow. The distinction matters for procurement, integration, and editor experience.

This document surveys nine categories of AI in CMS, cross-referenced against nine vendors. For each cell: is it shipping, beta, or roadmap? Orchard Core's specific position is then detailed separately because it is structurally different from commercial vendors — almost everything exists via a single ecosystem contributor.

---

## Feature-category definitions

| Category | What it means for CMS purposes |
|---|---|
| Authoring assistance | In-editor AI for drafting, rewriting, expanding, improving text |
| Auto-tagging | AI-generated metadata/taxonomy tags on content items or assets |
| Translation | AI-generated locale variants of content |
| Personalization | AI-driven dynamic content or audience segmentation |
| Semantic / vector search | Similarity-based retrieval, embedding indexes |
| Image generation | AI creation of images from prompts |
| Alt-text generation | AI-generated image descriptions on upload or request |
| Agent / workflow automation | Autonomous agents executing multi-step CMS tasks |
| Content-aware Q&A bots | RAG-based chat over a documentation or knowledge corpus |

Status taxonomy:
- **Shipping (GA)** — generally available to paying customers
- **Preview / Beta** — available but gated
- **Announced / Roadmap** — stated publicly, not available

---

## Feature-category matrix

### Authoring assistance

| Vendor | Status | Notes |
|---|---|---|
| Contentful | Shipping (GA) | AI Actions for rewrite, grammar, SEO; multi-provider (GPT-4, Claude, Gemini) [🔗](https://www.contentful.com/products/ai-actions/) |
| Sanity | Shipping (GA) | AI Assist plugin: instructions on fields/documents, long-form drafting, Canvas ghostwriter [🔗](https://www.sanity.io/ai-assist) |
| Storyblok | Shipping (GA) | AI Branding for on-brand copy; custom AI tokens for provider choice [🔗](https://www.storyblok.com/lp/ai-suite) |
| Umbraco | Mixed — Prompt shipping GA (Feb 2026); Agent/Copilot dev-stage | Umbraco.AI.Prompt (predefined field-level actions, on Marketplace); Umbraco.AI.Agent and Umbraco.AI.Copilot exist as open-source GitHub projects in early development [🔗](https://umbraco.com/blog/ai-intentionally/) |
| Sitecore (SitecoreAI) | Shipping (GA, Nov 2025) | 20+ agents in Agentic Studio [🔗](https://www.sitecore.com/company/newsroom/press-releases/2025/10/sitecore-unveils-sitecoreai-ushering-in-the-ai-first-era-of-digital-experience) |
| Adobe AEM | Shipping (GA) | Generate Variations via Azure OpenAI/Firefly in Universal Editor; agentic agents [🔗](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/ai-in-aem/overview) |
| Optimizely | Shipping (GA) | Opal Chat for CMS; Content Model Creation and Refresh Analysis agents [🔗](https://support.optimizely.com/hc/en-us/articles/23727985454861-Optimizely-Opal-and-AI-features) |
| Kentico | Shipping (GA) | AIRA assistant: on-brand content, variations, SEO/GEO metadata [🔗](https://www.kentico.com/platform/aira) |
| **Orchard Core first-party** | **Absent** | No inline AI in core |
| **Orchard Core ecosystem** | Available via CrestApps | Admin chat window (not inline editor); DotNest ships CrestApps AI Chat [🔗](https://dotnest.com/blog/orchard-core-integrated-ai-modules-now-available) |

### Auto-tagging

| Vendor | Status | Notes |
|---|---|---|
| Contentful | Shipping (GA) | AI Image Tagging auto-adds asset metadata [🔗](https://www.contentful.com/products/ai/) |
| Sanity | Shipping (GA) | AI Assist populates metadata fields; Content Agent audits missing fields [🔗](https://www.sanity.io/content-agent) |
| Storyblok | Not evident | No dedicated auto-tagging feature found |
| Umbraco | Shipping (GA) | Umbraco.AI.Prompt includes tagging as predefined action |
| Sitecore (via Content Hub) | Shipping | Content Hub DAM AI tagging; full SitecoreAI integration pending |
| Adobe AEM | Shipping (GA) | Adobe Sensei Smart Tags for images, videos, documents [🔗](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/assets/manage/smart-tags) |
| Optimizely | Not evident in CMS tier | — |
| Kentico | Shipping (GA) | AIRA image tagging and classification |
| **Orchard Core first-party** | **Absent** | — |
| **Orchard Core ecosystem** | **None identified** | — |

### Translation

| Vendor | Status | Notes |
|---|---|---|
| Contentful | Shipping (GA, Premium) | AI Actions translation; multi-model comparison [🔗](https://www.contentful.com/blog/best-llm-translation/) |
| Sanity | Shipping (GA) | AI Assist content translation; dedicated Translate Agent Action [🔗](https://www.sanity.io/docs/studio/ai-assist-content-translation) |
| Storyblok | Shipping (Beta/Labs) | AI Translations supports 34+ languages [🔗](https://www.storyblok.com/lp/ai-translations) |
| Umbraco | Shipping (GA) | Umbraco.AI.Prompt includes translation |
| Sitecore | Available via Agentic Studio | Translation within agent workflows |
| Adobe AEM | Shipping (GA) | Generate Variations supports localized copy |
| Optimizely | Not found as discrete feature | — |
| Kentico | Shipping (GA) | AIRA translation: individual, linked, bulk queue; iterative releases through 2025 [🔗](https://community.kentico.com/blog/xperience-by-kentico-refresh-september-22-2025) |
| **Orchard Core first-party** | **Absent** | ContentLocalization module exists; AI-assisted translation absent |
| **Orchard Core ecosystem** | **None identified** | — |

### Personalization

| Vendor | Status | Notes |
|---|---|---|
| Contentful | Shipping (GA) | AI Suggestions for personalization; audience refinement; experimentation [🔗](https://www.contentful.com/products/ai/) |
| Sanity | Not in product | Content backend; personalization via consuming apps |
| Storyblok | Roadmap (early 2026) | Strata — vector data layer for semantic personalization [🔗](https://sengo.com/resources/news/article/storybloks-next-chapter/) |
| Umbraco | Not evident as first-party | Ecosystem-delivered |
| Sitecore | Shipping (GA) | CDP + Personalize bundled into SitecoreAI; context-aware content agents |
| Adobe AEM | Shipping (GA) | AI in Adobe Journey Optimizer; agentic personalization; AEM Sites Optimizer [🔗](https://business.adobe.com/ai/agentic-ai.html) |
| Optimizely | Shipping (GA) | Contextual bandits for 1:1 personalization (GA 2025); experimentation agents [🔗](https://www.optimizely.com/products/personalization/) |
| Kentico | Shipping (GA) | AIRA customer journey analysis; campaign performance insights |
| **Orchard Core first-party** | **Absent** | No personalization engine |
| **Orchard Core ecosystem** | **Absent** | No AI personalization module identified |

### Semantic / vector search

| Vendor | Status | Notes |
|---|---|---|
| Contentful | Not evident | — |
| Sanity | Shipping (GA) | Embeddings Index for AI Assist reference fields; Content Agent schema-aware retrieval |
| Storyblok | Roadmap (early 2026) | Strata vector data layer |
| Umbraco | Not evident | — |
| Sitecore | Via Sitecore Search | AI integration unclear from public sources |
| Adobe AEM | Shipping (GA) | Generate Variations uses embedding retrieval |
| Optimizely | Shipping (GA) | GEO Schema Optimization Agent for LLM discoverability |
| Kentico | Via Docs MCP Server | AI agents search Xperience docs; KentiCopilot uses MCP servers [🔗](https://community.kentico.com/resource-hub/xperience-by-kentico-ai-development-hub) |
| **Orchard Core first-party** | **Partial — infrastructure only** | OrchardCore.Indexing added Vector type for embedding-based similarity indexing (Aug 2025); Azure AI Search module enhanced [🔗](https://orcharddojo.net/blog/orchard-harvest-2025-tickets-on-sale-add-vector-and-complex-document-type-support-to-allow-indexing-complex-objects-this-week-in-orchard-08-08-2025) |
| **Orchard Core ecosystem** | Shipping via CrestApps | AI Data Sources; AI Knowledge Base Indexing (RAG, April 2026) [🔗](https://orcharddojo.net/blog/ai-knowledge-base-indexing-arguments-source-generation-this-week-in-orchard-10-04-2026) |

### Image generation

| Vendor | Status | Notes |
|---|---|---|
| Contentful | Shipping (GA) | AI Actions AI Image Generator |
| Sanity | Shipping (GA) | AI Assist generates for image fields; Canvas image generation |
| Storyblok | Not evident as built-in | — |
| Umbraco | Not evident | — |
| Sitecore | Via Content Hub | Express/Firefly-style generation; full integration pending |
| Adobe AEM | Shipping (GA) | Generate Variations uses Adobe Firefly [🔗](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/generative-ai/generative-ai-in-aem) |
| Optimizely | Shipping (GA) | Library (DAM) AI image generation from CMS picker |
| Kentico | Not evident | — |
| **Orchard Core first-party** | **Absent** | — |
| **Orchard Core ecosystem** | **Absent** | — |

### Alt-text generation

| Vendor | Status | Notes |
|---|---|---|
| Contentful | Shipping (GA) | AI Actions alt text on upload [🔗](https://www.contentful.com/blog/alt-text-ai/) |
| Sanity | Shipping (GA) | AI Assist for image descriptions / alt text |
| Storyblok | Shipping (GA) | AI Alt Text on upload, one-click in asset manager |
| Umbraco | Shipping (GA) | Umbraco.AI.Prompt alt-text generation |
| Sitecore (SitecoreAI) | Not confirmed | No specific alt-text feature confirmed at launch |
| Adobe AEM | Shipping (GA) | Smart Tags; Generate Variations provides copy |
| Optimizely | Not evident | — |
| Kentico | Shipping (GA) | AIRA alt-text automation |
| **Orchard Core first-party** | **Absent** | Manual alt text entry only |
| **Orchard Core ecosystem** | **Absent** | — |

### Agent / workflow automation

| Vendor | Status | Notes |
|---|---|---|
| Contentful | Shipping (GA) | AI Actions automation + workflow triggers; audit logging [🔗](https://www.contentful.com/products/ai-actions/automation-and-workflows/) |
| Sanity | Shipping (GA) | Agent Actions API (Generate, Transform, Translate); schema-validated, creates drafts [🔗](https://www.sanity.io/agent-actions) |
| Storyblok | Shipping (GA, Mar 2026) | FlowMotion (n8n-powered) GA-launched 31 March 2026 as Enterprise add-on; MCP Server shipping separately [🔗](https://www.storyblok.com/mp/storyblok-introduces-flowmotion) |
| Umbraco | Shipping (Beta) | MCP Server launch announced at Codegarden 2025 (Q2 2025); 315+ Management API endpoints per Umbraco docs; Umbraco.AI.Agent open-source [🔗](https://umbraco.com/blog/unveiling-umbraco-mcp-server/) |
| Sitecore (SitecoreAI) | Shipping (GA, Nov 2025) | Agentic Studio 20+ agents; no-code agent builder |
| Adobe AEM | Shipping (GA) | Brand Experience, Content Advisor, Governance agents; Edge Delivery Services coding agents [🔗](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/ai-in-aem/agents/overview) |
| Optimizely | Shipping (GA) | Opal agent orchestration platform |
| Kentico | Shipping (GA) | KentiCopilot MCP developer agent; Management API MCP Server; AIRA Agentic Marketing Suite |
| **Orchard Core first-party** | **Absent** | — |
| **Orchard Core ecosystem** | Shipping via CrestApps | Orchard Core AI Agent (feature management, tenant creation, user admin, email/SMS); MCP Client (remote + local) [🔗](https://github.com/CrestApps/CrestApps.OrchardCore) |

### Content-aware Q&A bots

| Vendor | Status | Notes |
|---|---|---|
| Contentful | Via Analytics (Beta) | Agentic analytics beta; no dedicated doc Q&A |
| Sanity | Shipping (GA) | Content Agent research/audit/answer; AI Assist chat |
| Storyblok | Via MCP Server | External agent access; no native Q&A bot |
| Umbraco | Shipping (Beta) | MCP Server for AI tools via Management API |
| Sitecore | Via Agentic Studio | Agents research and answer within workflow context |
| Adobe AEM | Shipping (GA) | AI Assistant conversational interface for AEM docs [🔗](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/ai-in-aem/ai-assistant/ai-assistant-in-aem) |
| Optimizely | Shipping (GA) | Opal Chat for CMS with knowledge-base query |
| Kentico | Shipping (GA) | Xperience docs MCP Server; AIRA conversational interface |
| **Orchard Core external** | Shipping (Gurubase) | Orchard Core Guru: RAG over repo, docs, Orchard Dojo. External hosted service, not a product integration [🔗](https://gurubase.io/g/orchard-core) |
| **Orchard Core ecosystem** | Shipping via CrestApps | AI Chat Interactions: ad-hoc chat with document upload + RAG [🔗](https://crestapps.com/orchard-core/integrating-ai-features-into-your-orchard-core-project-a-guide-for-net-developers) |

---

## Orchard Core — detailed positioning

### First-party vs ecosystem boundary

**First-party** = shipped in `OrchardCMS/OrchardCore` as `OrchardCore.*` NuGet packages.
**Ecosystem** = third-party modules published separately.

**No AI-specific modules live in the core repository.** `OrchardCore.Search.AzureAI` is first-party; `OrchardCore.Indexing` gained a Vector type for similarity indexing in August 2025. These are **infrastructure primitives**, not end-user-facing AI features.

Every end-user AI feature — chat, agents, authoring assistance, RAG, MCP integration — comes from **CrestApps (`CrestApps.OrchardCore.AI`)**, an open-source third-party module by Mike Alhayek.

### Gurubase

Gurubase — an open-source RAG platform (Apache-2.0 per secondary coverage; the project's GitHub URL should be re-verified if licensing specifics matter) — hosts an Orchard Core Guru at `gurubase.io/g/orchard-core`, ingesting three sources: the GitHub repo, `docs.orchardcore.net`, and Orchard Dojo blog posts. It answers questions about the framework via LLM with source citations.

**This is not an Orchard Core feature.** It is an externally hosted service that consumes public Orchard Core content. The project links to it via a README badge. There is no API integration, no widget for Orchard-powered sites, no official maintenance relationship.

> 📚 [Orchard Dojo — Introducing Orchard Core Guru](https://orcharddojo.net/blog/introducing-orchard-core-guru-on-gurubase-io-improve-audit-trail-views-this-week-in-orchard-10-01-2025); [Gurubase docs](https://docs.gurubase.ai/introduction); [Gurubase GitHub](https://github.com/Gurubase/gurubase).

### DotNest AI suite

DotNest (Lombiq's Orchard Core SaaS) made CrestApps AI modules available to tenants in August 2025. Four modules marked "experimental":

- AI Connection Management (OpenAI, Gemini, DeepSeek, Azure OpenAI)
- AI Chat (admin-area chat against a configured model)
- Orchard Core AI Agent (manage content types, items, features, users)
- OpenAI Chat (provider-specific)

**DotNest is not shipping original AI features.** It is making CrestApps modules accessible via its hosting platform. The modules are the same NuGet packages available to any Orchard Core developer.

> 📚 [DotNest — Orchard Core-integrated AI modules now available](https://dotnest.com/blog/orchard-core-integrated-ai-modules-now-available).

### CrestApps AI suite

`CrestApps.OrchardCore.AI` by Mike Alhayek. Stable v1.2.1 targets OC 2.1–2.3; preview v2.0.0 targets OC 3.0+.

| Module | Capability |
|---|---|
| AI (core) | Foundation — profile management, connection management, orchestration |
| AI Chat | Admin chat UI over a configured AI profile |
| AI Chat Interactions | Ad-hoc chat with document upload (PDF, OpenXML) and RAG |
| AI Data Sources | Provider-agnostic data source management (Azure AI Search, Elasticsearch, MongoDB) |
| AI Copilot Orchestrator | GitHub Copilot SDK-based orchestration |
| Orchard Core AI Agent | Capabilities-based agent: feature management, tenant creation, user management, email/SMS |
| MCP Client | Connect to remote MCP servers via SSE |
| Local MCP Client | Connect to local MCP servers via Stdio (Docker) |
| Knowledge Base Indexing | Chunk, embed, index source documents into vector knowledge base for RAG (April 2026) |

**Supported providers**: Azure OpenAI, OpenAI (and OpenAI-compatible), Azure AI Inference, Ollama.

> 📚 [GitHub — CrestApps OrchardCore](https://github.com/CrestApps/CrestApps.OrchardCore); [NuGet](https://www.nuget.org/packages/CrestApps.OrchardCore.AI/).

### Community modules beyond CrestApps

**No other community AI modules were found during research.** There is no Orchard Core package for auto-tagging, AI translation, alt-text generation, image generation, or personalization from any source other than CrestApps.

---

## Gaps in Orchard Core's AI story

Categories where no first-party feature *and* no ecosystem module was identified:

1. **In-editor authoring assistance** — no inline AI toolbar or field-level AI instruction system comparable to Contentful AI Actions, Sanity AI Assist, or Storyblok Branding
2. **Alt-text generation** — no module provides AI-generated alt text; especially notable given Storyblok, Umbraco, Kentico ship this as standard
3. **AI translation** — content localization infrastructure exists; AI-powered locale generation does not
4. **AI image generation** — no first-party or ecosystem module
5. **Auto-tagging** of content or assets
6. **Personalization** — no personalization engine, AI or otherwise, in the ecosystem
7. **SEO / GEO optimization** — no AI-driven metadata or structured-data tooling

---

## Observations without editorial judgment

- **The core/ecosystem boundary is significant for Orchard Core.** Every other vendor ships AI features through their own product team. Orchard Core's AI story depends entirely on CrestApps, a single maintainer.
- **MCP as emerging integration layer.** Umbraco, Storyblok, Sitecore, and Kentico all ship or reference MCP Server support. CrestApps adds MCP Client to Orchard Core. Whether MCP becomes a durable standard or a 2025 moment is an open question.
- **Inline editor integration vs admin chat.** Most vendors with authoring assistance place it at the field or document level inside the editor. CrestApps places Orchard Core AI as an admin-side chat. Different UX postures with different editor adoption curves.
- **Alt-text and translation are the most-shipped categories.** Both absent in Orchard Core.
- **Personalization requires a separate platform at mid-market.** Headless CMS vendors (Sanity, Storyblok) don't include personalization. It's a DXP-tier capability. Orchard Core's absence is consistent with its positioning.
- **Gurubase's relationship to Orchard Core is looser than the README badge implies.** Externally hosted service maintained by a third party consuming public data.
- **Storyblok's most ambitious AI features mixed shipping and roadmap** — FlowMotion GA-launched as an Enterprise add-on in March 2026; Strata (vector data layer for semantic personalization and search) remains roadmap.

---

## Source incentives

| Source | Incentive | How to read |
|---|---|---|
| Contentful / Sanity / Storyblok product pages | Direct marketing of AI features | Accurate on existence, optimistic on breadth |
| Umbraco AI blog posts | Direct marketing of first-party roadmap | Specific and technical in "AI, intentionally" — more credible than most |
| Adobe Experience League | Enterprise documentation | Specific, configuration-grade, version-tagged — high confidence |
| Sitecore press releases | Launch marketing | Real at launch, specifics less verifiable |
| Kentico community changelog | Release-level documentation | High confidence; granular and version-tagged |
| DotNest / Orchard Dojo posts | Lombiq commercial content | "Experimental" labels reflect genuine maturity risk |
| CrestApps GitHub / NuGet | Project maintainer's own code | High confidence on feature existence; single-maintainer bus factor |
| Third-party AI-in-CMS comparison articles | Marketing or affiliate | Verify specifics |

---

## Related

- [`composable-dxp-position.md`](./composable-dxp-position.md) — the "agentic orchestration" frame Forrester moved to in 2025
- [`../organisation/lombiq-and-ecosystem-economics.md`](../organisation/lombiq-and-ecosystem-economics.md) — Lombiq's relationship to CrestApps via DotNest hosting
- [`../competitive/orchard-vs-umbraco.md`](../competitive/orchard-vs-umbraco.md) — the AI gap in head-to-head comparison
