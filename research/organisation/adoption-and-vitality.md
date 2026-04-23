---
description: Research on Orchard Core's adoption size and community vitality — the honest picture from GitHub data, third-party trackers, and activity signals, with the gaps made explicit
tags: [research, organisation, adoption, vitality, community, orchardcore]
audience: { human: 40, agent: 60 }
purpose: { research: 80, reference: 20 }
---

# Adoption and Vitality

Research for readers who need **an honest size assessment** of Orchard Core — how many deployments exist, how big the community is, and how active development actually is. No one knows the true install count because the project has no telemetry. The picture has to be assembled from proxies.

## Context

Orchard Core ships without telemetry. The project has no first-party count of installs or active sites. Adoption figures circulate in blog posts and aggregator pages, but every one of them is either self-reported by someone with an incentive or inferred from detection signals that systematically miss headless and decoupled deployments — which are a substantial share of Orchard Core's real use.

This document assembles the adoption picture from three kinds of signal:

1. **Repo activity** — stars, forks, commits, issues, PRs — legible and current but a weak proxy for actual usage
2. **Detection-based trackers** — Wappalyzer, W3Techs, BuiltWith, Enlyft — undercount for any CMS that runs headless or hides its identity in page source
3. **Community vitality** — conference attendance, weekly content cadence, Discord activity, awards — indirect but resistant to the same biases

The comparison with Umbraco is included deliberately. Umbraco is the dominant OSS .NET CMS by adoption, and the gap tells a real story.

---

## Repo activity — the primary source

### OrchardCMS/OrchardCore — snapshot

| Metric | Value | Source |
|---|---|---|
| Stars | 8,066 | [GitHub API](https://api.github.com/repos/OrchardCMS/OrchardCore) |
| Forks | 2,561 | GitHub API |
| Watchers | 329 | GitHub API |
| Open issues | 911 | GitHub API |
| Created | 2014-11-19 | GitHub API |
| Last push | 2026-04-22 | GitHub API |
| Contributors (lifetime) | 150+ | Contributors API |
| License | BSD-3-Clause | GitHub API |

> 📄 `gh api repos/OrchardCMS/OrchardCore` — snapshot; re-query for current values.

### Commit velocity trend

`gh api repos/OrchardCMS/OrchardCore/stats/participation` reports 52 weeks of commit counts:

| Window | Commits |
|---|---|
| Last 12 weeks | 230 |
| Prior 12 weeks | 142 |
| Trailing 52 weeks total | 755 |

> 📄 Source: GitHub participation stats — rolling-window cached endpoint; point-in-time snapshot that shifts as the window advances.

The trend is **accelerating** despite the release gap since v2.2.1 (October 2025). Development velocity has gone up ~60% comparing the most recent 12 weeks to the prior 12-week window. This is a concrete finding that pushes against any narrative of a stalling project.

### Release cadence

Full release list and cadence discussion lives in [`governance-and-stewardship.md`](./governance-and-stewardship.md). Summary: three stable releases on the 2.1 branch between November 2024 and August 2025, followed by v2.2.0 and v2.2.1 (August/October 2025), with no tagged release in the ~6 months since. Strict semantic versioning.

## Detection-based adoption signals

None of these are install counts. They are **detection counts** — websites where a third-party tool recognised Orchard Core in the HTML, headers, or response fingerprints. All of them undercount any CMS deployed in headless or decoupled mode, which is a meaningful share of Orchard Core's real usage.

| Tracker | Orchard Core | Umbraco | Notes |
|---|---|---|---|
| Wappalyzer | ~4,500 detected sites | ~20,000 detected sites | Wappalyzer detects fingerprints in browser-observable responses; headless deployments invisible |
| W3Techs | below 0.1% of known-CMS sites | below 0.1% of known-CMS sites (one source cited 0.05%) | W3Techs rounds below its visibility threshold |
| Enlyft | ~370 companies tracked | large | Enlyft uses data-broker signals; methodology opaque |
| StackShare | 4 companies self-reported | many | Self-selection bias |
| NuGet downloads (OrchardCore.Application.Cms.Targets) | — | — | Not queried in this research; a stronger adoption proxy |

> 📚 Sources: [Wappalyzer — Orchard Core](https://www.wappalyzer.com/technologies/cms/orchard-core/); [Wappalyzer — Umbraco](https://www.wappalyzer.com/technologies/cms/umbraco/); [Enlyft — Orchard Core market share](https://enlyft.com/tech/products/orchard-core); [W3Techs — Orchard](https://w3techs.com/technologies/details/cm-orchard).

### Notable detected deployments

Wappalyzer exposes a sample of detected domains per technology. For Orchard Core, detected deployments include:

- **euprava.gov.rs** — Serbian national government portal
- **account.meritain.com** — US health insurance (Aetna subsidiary)
- **boxnow.gr** — Greek parcel lockers

For Umbraco (same source, for context): **search.brave.com, allabolag.se, mondialrelay.fr, cinemark.com, dubailand.gov.ae**.

> 📚 [Wappalyzer — Orchard Core deployments](https://www.wappalyzer.com/technologies/cms/orchard-core/); [Wappalyzer — Umbraco deployments](https://www.wappalyzer.com/technologies/cms/umbraco/).

Both sides have named real-world deployments at meaningful scale. The aggregate gap is real, but Orchard Core's detected footprint includes governmental and enterprise deployments that are not toys.

## Self-reported figures (treat with caution)

| Claim | Source | Incentive |
|---|---|---|
| "700,000+ websites" powered by Umbraco | Umbraco marketing | Self-reported; dominant self-framing |
| "~500,000 active installs" for Umbraco | Umbraco HQ | Self-reported; not independently audited |
| "7,200+ sites created since 2014" on DotNest | DotNest home page | Lombiq self-reported; includes all historical tenants |

> 📚 Sources as linked; [Umbraco Open Books](https://umbraco.com/about-us/open-books/) for the most defensible Umbraco figures.

No equivalent self-reported figure for Orchard Core's global install base exists. The absence of a marketing function is itself a data point — Umbraco HQ has a commercial incentive to count, Orchard Core has no one whose job is counting.

## Community vitality signals

### Orchard Harvest conference

Annual community conference.

| Year | Location | Organiser |
|---|---|---|
| 2024 | Las Vegas | Lombiq + community |
| 2025 | Prague, Hotel Botanique (11–12 Nov) | Lombiq via Tickettailor |
| 2026 | Announced | Lombiq |

> 📚 [Harvest 2025 ticket page](https://www.tickettailor.com/events/lombiqtechnologiesltd/1790102); [Orchard Core — Harvest 2024](https://orchardcore.net/harvest-2024); [Harvest 2026 page](https://orchardcore.net/harvest).

Harvest attendance figures are not publicly reported. For comparison, Umbraco's community reports 1,200+ meetup attendees across 67 worldwide meetups in 2024 (Codegarden itself draws attendance in the four-figure range separately). The Harvest conference is an order of magnitude smaller than Umbraco's community footprint — this is a comparison of scale, not quality.

> 📚 [Umbraco Community Quarterly July 2024](https://umbraco.com/blog/umbraco-community-quarterly-july-2024).

### Weekly content cadence

**"This Week in Orchard"** is published on [OrchardDojo.net](https://orcharddojo.net/blog/tags/) every week. Sample posts from recent months:

- [New User Display Name shape, Jean-Thierry Kéchichian Community Award 2025 — 24 Oct 2025](https://orcharddojo.net/blog/new-user-display-name-shape-jean-thierry-kechichian-community-award-2025-this-week-in-orchard-24-10-2025)
- [Orchard Harvest 2026 location, bulk option for attaching localization part — 27 Mar 2026](https://orcharddojo.net/blog/orchard-harvest-2026-location-bulk-option-for-attaching-localization-part-to-content-types-this-week-in-orchard-27-03-2026)
- [AI Knowledge Base Indexing — 10 Apr 2026](https://orcharddojo.net/blog/ai-knowledge-base-indexing-arguments-source-generation-this-week-in-orchard-10-04-2026)
- [Orchard 1.11 release — 16 Jan 2026](https://orcharddojo.net/blog/orchard-1-11-release-use-slnx-solution-file-format-this-week-in-orchard-16-01-2026)

A weekly cadence sustained across years is a reliable vitality signal — it requires enough activity in the project to fill a weekly digest. Lombiq operates this; see [`lombiq-and-ecosystem-economics.md`](./lombiq-and-ecosystem-economics.md) for why that matters.

### Discord

Orchard Core maintains a Discord community at [orchardcore.net/discord](https://orchardcore.net/discord). Member count and message-volume stats are not publicly exposed, but the README's Discord badge appears with a Discord server ID (`551136772243980291`) indicating the server exists and is linked as primary real-time channel.

### Named community awards

The **Jean-Thierry Kéchichian Community Award** is given annually to a community contributor. The award is named after a top-four lifetime contributor who died in 2021. A named annual award with years-long continuity indicates enough community coherence to operate one.

> 📚 [This Week in Orchard, 24 Oct 2025](https://orcharddojo.net/blog/new-user-display-name-shape-jean-thierry-kechichian-community-award-2025-this-week-in-orchard-24-10-2025).

### Localization community

[Crowdin — Orchard Core project](https://crowdin.com/project/orchard-core) is the community's active translation hub. The README exposes a Crowdin badge showing localization progress.

A Chinese-language community exists with its own QQ group linked from the README, separate from the primary English-language Discord.

> 📄 [OrchardCMS/OrchardCore README](https://github.com/OrchardCMS/OrchardCore/blob/main/README.md).

### Gurubase — an external adoption proxy

[Gurubase.io/g/orchard-core](https://gurubase.io/g/orchard-core) is a third-party AI assistant trained on Orchard Core's docs, GitHub repo, and OrchardDojo blog. The fact that a commercial AI-Q&A service picked Orchard Core as one of its supported "gurus" is a mild indicator of searchable user demand for the platform.

See [`../trends/ai-in-cms.md`](../trends/ai-in-cms.md) for a deeper treatment of the Gurubase relationship.

## Developer onboarding — a known friction point

The project maintainers ran a public community survey specifically asking about the learning curve.

> 📚 [GitHub Discussion #18330 — Survey results: Improving the Orchard Core starting experience](https://github.com/orgs/OrchardCMS/discussions/18330).

The discussion's existence — and its content — is itself a signal: Orchard Core's maintainers acknowledge onboarding friction as a named problem, and treat it as important enough to commission a survey. G2 and SourceForge reviews consistently cite a steep learning curve as the main complaint alongside specific areas of the admin UI being complex.

> 📚 [Orchard Core Reviews 2026 — G2](https://www.g2.com/products/orchard-core/reviews).

For a framework-and-CMS with as many load-bearing abstractions as Orchard Core (shells, shapes, YesSql, the display driver pipeline, recipes, content parts, content fields), the learning curve is structural. Competitive platforms with shallower abstraction stacks (Umbraco's Document Types + Razor, Piranha's lightweight API) are genuinely easier to pick up for developers without prior exposure.

## The headline comparison

| Dimension | Orchard Core | Umbraco | Comparability |
|---|---|---|---|
| Self-reported install base | Not reported | ~500k (HQ figure) | Umbraco has a marketing function; Orchard does not |
| Wappalyzer detected sites | ~4,500 | ~20,000 | Both undercounted; ratio is directional |
| GitHub stars | 8,066 | ~4,000 | Orchard higher — but stars correlate with developer interest, not deployment count |
| Contributors (lifetime) | 150+ | larger | Ecosystem activity signals |
| Community partner programme | No formal programme | 1,500+ Solution Partners; 113 MVPs (2025) | Large structural gap |
| Conference scale | Harvest (order 10²) | Codegarden + 1,200+ meetup attendees across 67 meetups | Umbraco is an order of magnitude larger |
| Dedicated job boards | None visible | UmbracoDeveloper.com + Our-Umbraco forum jobs | Umbraco has a visible job market |

> 📚 Sources: Orchard Core GitHub API, Wappalyzer; [Umbraco — The Umbraco MVPs 2025](https://umbraco.com/blog/the-umbraco-mvps-2025/); [Umbraco Community Quarterly July 2024](https://umbraco.com/blog/umbraco-community-quarterly-july-2024); [Umbraco partners](https://umbraco.com/partners/).

The **honest read**: Orchard Core has real adoption (government portals, health insurance, retail logistics), a genuinely active development velocity, and a coherent global community. Umbraco is an order of magnitude larger by every visible metric. Neither of those observations contradicts the other.

---

## Gaps

- **True active-install count** for Orchard Core — not reported by the project; cannot be inferred from public signals.
- **NuGet download stats** for `OrchardCore.Application.Cms.Targets` — stronger proxy than GitHub stars, not queried in this research.
- **Harvest attendance figures** — not publicly reported.
- **Discord member and message-volume counts** — not publicly visible via the badge API; would require server-owner access.
- **Job market signal** — search for "Orchard Core developer" on general job boards returns noise (unrelated companies named "Orchard"); a targeted analysis using keywords like `OrchardCMS`, `OrchardCore`, `Orchard CMS`, `YesSql` would give a cleaner picture.
- **Geographic distribution** — some signal (Serbian government, Greek logistics, Chinese community) but no systematic picture.
- **Trend over time** — this document is a snapshot; whether adoption is growing, flat, or declining is not established.

---

## Source incentives

| Source | Incentive | How to read |
|---|---|---|
| Umbraco HQ marketing | Commercial company advertising its own scale | Upper-bound estimate; unaudited |
| Lombiq / DotNest | Commercial operator with Orchard Core success as core asset | Directionally honest, framing favourable |
| Wappalyzer / W3Techs / BuiltWith / Enlyft | Detection-based trackers selling market-research products | Consistent undercount of headless/decoupled deployments; internally consistent |
| GitHub API | No agenda | Primary source; ground truth for repo activity |
| Community survey (Discussion #18330) | Maintainers asking their own users | Credible for friction signals; directional rather than quantitative |
| G2 / SourceForge / product-review sites | Self-selected reviewers | Useful for sentiment direction; unreliable for absolute quality |
| [Customer corpus](../customer/README.md) | Systematic extraction from public forums | Cross-reference for sentiment claims made here |

---

## Related

- [`governance-and-stewardship.md`](./governance-and-stewardship.md) — repo activity translated into governance signals
- [`lombiq-and-ecosystem-economics.md`](./lombiq-and-ecosystem-economics.md) — the commercial gravity that sustains the vitality signals above
- [`framework-vs-cms-identity.md`](./framework-vs-cms-identity.md) — adoption numbers look different once you accept that a meaningful share of deployments are not "CMS sites"
- [`../customer/README.md`](../customer/README.md) — raw user voice corpus; cross-reference for sentiment claims
- [`../competitive/orchard-vs-umbraco.md`](../competitive/orchard-vs-umbraco.md) — the adoption-gap comparison in dimension-by-dimension detail
