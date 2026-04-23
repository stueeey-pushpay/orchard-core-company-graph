---
description: Research on who actually governs Orchard Core — the BDFL convention, the .NET Foundation's custodial role, the commercial contributors who ship the work, and the gap between what external sources claim about stewardship and what the commit log shows
tags: [research, organisation, governance, stewardship, orchardcore]
audience: { human: 40, agent: 60 }
purpose: { research: 85, reference: 15 }
---

# Governance and Stewardship

Research for readers who need to know **who decides, who ships, and who to talk to** on Orchard Core. Governance is not documented in a single authoritative page; this document triangulates from the repo, the .NET Foundation listing, external commentary, and the commit history.

## Context

Orchard Core presents itself as a .NET Foundation project with a BSD-3-Clause licence and a community of contributors. There is no published steering-committee charter, no visible decision-making RFC process, and no announced succession plan. The actual governance has to be inferred from three overlapping signals: the .NET Foundation's custodial role, the individuals who merge PRs and shape architectural direction, and the commercial organisations whose employees sustain the work.

These three signals do not tell a consistent story. The .NET Foundation page names a maintainer that does not appear in recent commit activity. External commentary names a benevolent dictator. The commit log and PR reviewers point to a broader working group with one commercial contributor visible above the rest.

---

## The .NET Foundation listing

📚 The [.NET Foundation project page](https://dotnetfoundation.org/projects/project-detail/orchard-core) names Orchard Core as a member project, records its BSD-3-Clause licence, and states the project is "developed and maintained by americaneagle.com." The Foundation's role is custodial — it holds the trademark and IP governance but does not operate the project day-to-day.

No primary-source activity from americaneagle.com is visible in the last year of commit history or in the most recent merged PRs. This is a gap, not a refutation — the company may contribute in ways that do not surface to the commit log (documentation, infrastructure, financial support, employee time for individuals committing under personal handles). The claim should be verified before being relied upon.

> 💭 **Unverified.** The "americaneagle.com" claim on the .NET Foundation page cannot be corroborated from the commit log or public contributor bios examined in this research.

## The BDFL convention

External commentary consistently describes **Sébastien Ros (Microsoft)** as the project's benevolent dictator. This framing is echoed across third-party sources but is not asserted in any Orchard Core-owned page examined. Ros's [GitHub profile](https://github.com/sebastienros) identifies him as working at Microsoft (on the Aspire team, per his profile bio) and lists Orchard alongside his other open-source projects (YesSql, Jint, Fluid, Esprima, Parlot).

Ros is the architect of record for the technology choices that define Orchard Core: YesSql (the document abstraction over relational databases), Fluid (Liquid templating), Jint (JavaScript engine), and Parlot (parser combinator). These are his personal open-source projects that Orchard Core depends on. That dependency concentration — multiple load-bearing dependencies authored by one maintainer — is itself a governance fact.

> 📄 [GitHub — sebastienros](https://github.com/sebastienros) — Microsoft employee (Aspire team), Bellevue WA. The "benevolent dictator" label comes from third-party commentary, not the profile itself.

## Who actually ships

Primary-source commit data from the GitHub API tells a different story from the BDFL framing. Two windows matter: lifetime (who built the project over its history) and recent (who is sustaining it now).

### Lifetime commit leaders (top 10)

| Rank | Login | Commits | Identified as | Affiliation |
|------|----|----|----|----|
| 1 | `agriffard` | 2,025 | Antoine Griffard | Microsoft MVP, France, independent |
| 2 | `sebastienros` | 1,170 | Sébastien Ros | Microsoft |
| 3 | `hishamco` | 803 | Hisham Bin Ateya | Yemen, independent |
| 4 | `jtkech` | 773 | Jean-Thierry Kéchichian | Freelance, France |
| 5 | `MikeAlhayek` | 766 | Mike Alhayek | Own consultancy, Las Vegas |
| 6 | `Jetski5822` | 467 | Nicholas Mayne | Independent, London |
| 7 | `deanmarcussen` | 392 | Dean Marcussen | Independent, Wellington NZ |
| 8 | `Skrypt` | 369 | Jasmin Savard | Independent, Québec |
| 9 | `renovate[bot]` | 294 | — | Automated dependency bot |
| 10 | `gvkries` | 188 | Georg von Kries | Torsten Leithold & Georg von Kries GbR, Hannover |

> 📄 Source: [`gh api repos/OrchardCMS/OrchardCore/contributors`](https://api.github.com/repos/OrchardCMS/OrchardCore/contributors) — snapshot; commit totals shift as the project evolves.

Piedone (Zoltán Lehóczky, Lombiq CEO) is at #11 with 175 lifetime commits. Lombiq employees as a group (Piedone, sarahelsaig, LombiqBot, and individual Lombiq developers contributing under personal handles) represent a significant cumulative share not visible at the individual rank level.

The **Jean-Thierry Kéchichian Community Award** — established in the Orchard Core community — commemorates a lifetime top-four contributor who died at the end of 2023. The award names a community figure important enough that his memory is preserved in an annual ceremony. [🔗 This Week in Orchard, October 2025](https://orcharddojo.net/blog/new-user-display-name-shape-jean-thierry-kechichian-community-award-2025-this-week-in-orchard-24-10-2025)

### Last-12-months commit activity

| Login | Commits (last 12m) | Role |
|----|----|----|
| `renovate[bot]` | 193 | Automated dependency PRs |
| `gvkries` | 120 | Independent, Germany |
| `hishamco` | 118 | Independent, Yemen |
| `MikeAlhayek` | 103 | Own consultancy |
| `Copilot` | 33 | Automated |
| `allcontributors[bot]` | 25 | Automated |
| `agriffard` | 23 | Microsoft MVP |
| `Piedone` | 20 | Lombiq CEO |
| `sebastienros` | 18 | Microsoft |
| `sarahelsaig` | 13 | Lombiq |

> 📄 Source: `gh api repos/OrchardCMS/OrchardCore/commits?since=<1-year-ago>` — snapshot.

The lifetime #1 contributor (`agriffard`) is not the recent-year leader. `gvkries`, `hishamco`, and `MikeAlhayek` are the three highest human committers in the last year. None of them are full-time Microsoft employees and none work for Lombiq. This is distributed governance in practice, even if it is not declared as such.

### Recent merged PRs and the Lombiq tag

A sample of merged PRs from April 2026 shows Lombiq's working pattern clearly. PRs from `sarahelsaig` (Sára Saighead) carry issue codes in their titles: `(Lombiq Technologies: OCORE-262)`, `(Lombiq Technologies: OSOE-925)`. The pattern indicates Lombiq maintains an internal issue tracker for work on OrchardCore — meaning Lombiq is treating OrchardCore contribution as part of its commercial engineering workflow, not as volunteer time.

> 📄 Sample: [merged PRs on OrchardCMS/OrchardCore](https://github.com/OrchardCMS/OrchardCore/pulls?q=is%3Apr+is%3Amerged) — `gh api repos/OrchardCMS/OrchardCore/pulls?state=closed&per_page=10&sort=updated&direction=desc`.

## Release governance

Release cadence is the most legible artefact of governance in practice.

| Version | Released | Notes |
|---|---|---|
| v1.0.0 | 2021-07-22 | First stable Orchard Core release |
| v1.8.x | 2024-01–2024-09 | Last 1.x branch |
| v2.0.0 | 2024-09-09 | System.Text.Json pivot; major breaking |
| v2.1.0 – v2.1.9 | 2024-11 – 2025-08 | Active point releases on 2.1 |
| v2.2.0 | 2025-08-19 | Minor release |
| v2.2.1 | 2025-10-07 | Most recent stable release found |

> 📄 Source: [GitHub Releases — OrchardCMS/OrchardCore](https://github.com/OrchardCMS/OrchardCore/releases).

After v2.2.1 (October 2025) there was a multi-month gap with no new tagged release. Commit activity continued through that period — trailing-12-week commits to `main` were 230, up from 142 in the prior 12-week window per GitHub's participation stats (these are point-in-time figures from a rolling-window cached endpoint; they shift as the window advances). Release cadence slowed while development velocity increased. The gap is worth noting but the cause is not visible from the commit log alone.

> 📄 `gh api repos/OrchardCMS/OrchardCore/stats/participation` — rolling window, point-in-time snapshot.

Version policy follows strict semantic versioning (patch releases contain no breaking changes; minor releases contain no breaking changes; majors contain breaking). Major versions are infrequent — one in the last two years — and upgrade paths are documented in the release notes. [🔗 2.0.0 release notes](https://docs.orchardcore.net/en/main/releases/2.0.0/)

## .NET version cadence as a forcing function

Orchard Core is coupled to the ASP.NET Core release train. Microsoft ships a new major .NET annually in November; Orchard Core must adopt the new target framework to stay current. [🔗 GitHub issue #16985 — .NET 9.0 support strategy](https://github.com/OrchardCMS/OrchardCore/issues/16985) shows the community negotiating multi-targeting, support windows, and breaking-change surface around .NET 9. This upstream dependency is a predictable forcing function on the project's release calendar — the cadence is not fully under the project's control.

## What a future reader should take from this

- Governance is **not formally documented**. No steering committee, no published charter, no visible succession plan.
- The project operates **BDFL-in-name, working-group-in-practice**. Ros's architectural authority is real; recent shipping work is spread across a handful of engineers at independent companies.
- **Lombiq has operational gravity**: internal issue tracker integration, weekly content (`This Week in Orchard`), and sustained commit volume. See [`lombiq-and-ecosystem-economics.md`](./lombiq-and-ecosystem-economics.md) for detail.
- The **.NET Foundation** holds the IP and lends legitimacy but is not operationally involved.
- **americaneagle.com** is named as maintainer on the .NET Foundation page but is invisible in commit data. This discrepancy has not been resolved in this research.
- **Release cadence slowed** after v2.2.1 while commit activity on `main` accelerated — worth watching, not yet explained.

---

## Comparison to Umbraco's governance

| Dimension | Orchard Core | Umbraco |
|---|---|---|
| Primary entity | .NET Foundation project; no company | Umbraco HQ (Denmark, private company, ~150 employees, PE-backed) |
| Decision model | BDFL convention + distributed contributor working group | Product-led by Umbraco HQ; formal Contributing Partners programme |
| Formal charter | Not published | Not published; commercial hierarchy substitutes |
| Bus factor | Concentrated in a small group + Lombiq | Lower; institutional resilience via PE-backed company |
| Funding | Contributor time paid by employers (Microsoft, Lombiq, independents) | Product revenue from Cloud / Heartcore / add-ons |

> 📚 Source: [Tracxn — Umbraco funding rounds](https://tracxn.com/d/companies/umbraco/__FaC2-nAwwQbtIkHWwn2E3M3J3z9Agqh37k2iKgUULQU/funding-and-investors); Umbraco Open Books page.

This comparison lives in more detail in [`../competitive/orchard-vs-umbraco.md`](../competitive/orchard-vs-umbraco.md).

---

## Gaps

- **americaneagle.com's actual role** — the .NET Foundation page claims maintenance; no primary-source activity corroborates this. Direct outreach or .NET Foundation records could confirm or revise.
- **Why the 6-month release gap** after v2.2.1 — whether intentional (batching towards a v2.3 or v3.0 release) or circumstantial.
- **Whether Microsoft still funds full-time Orchard Core work** — Ros appears to have shifted primary focus to Aspire/benchmarking at Microsoft while remaining a committer. The formal employment relationship between Microsoft and Orchard Core work is not public.
- **Steering committee history** — Orchard 1.x had an elected five-member steering committee with weekly public meetings ([🔗 bleroy 2012](https://weblogs.asp.net/bleroy/about-orchard-governance-and-microsoft)). Whether any equivalent structure was formally carried forward into Orchard Core is not documented in any source examined.
- **Succession plan** — no public statement exists on what happens if Ros steps away or if Lombiq's commercial priorities shift.

---

## Source incentives

| Source | Incentive | How to read |
|---|---|---|
| .NET Foundation project page | Custodial; presents member projects in a standard template | Factual on licence/foundation relationship; less reliable on maintainer identity |
| Sébastien Ros's GitHub bio | Self-authored | Credible on self-description; "benevolent dictator" is a self-adopted label |
| Lombiq / OrchardDojo communications | Commercial contributor positioning itself as project-central | Accurate on what they do; framing favourable to Lombiq |
| External comparison articles | Often partner or agency authored; some affiliate-marketing | Use for direction, verify specifics |
| GitHub API (contributors, commits, releases) | No authorship agenda | Primary source; treat as ground truth |

---

## Related

- [`lombiq-and-ecosystem-economics.md`](./lombiq-and-ecosystem-economics.md) — the commercial organisation most visibly shipping the work
- [`adoption-and-vitality.md`](./adoption-and-vitality.md) — community size and activity signals
- [`heritage-orchard-1-to-core.md`](./heritage-orchard-1-to-core.md) — the prior governance model (steering committee, Outercurve Foundation) the current model evolved from
