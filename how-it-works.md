---
description: How the knowledge graph works and how it stays trustworthy — a digital brain that stores verified data and reasons on demand, sustained by an immune system that rejects what cannot be proved
tags: [flywheel, knowledge-graph, verifiability, evidence-hierarchy, trust, immune-system]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# How This Works

A traditional knowledge base like Confluence takes complex domains and stores expert answers — pre-digested, highly readable, written for humans. This is not that. This is a digital brain. It stores the ingredients for producing those answers on demand: verified primary data, as current and accurate as possible, organized so an AI agent can reason across all of it simultaneously.

The distinction matters. Stored answers go stale the moment the world changes, and nobody notices. Stored data can be re-verified, re-combined, and reasoned over fresh for each question. The answer to "what's the blast radius of changing display management?" draws on framework contracts, module implementations, theme consumers, and recipe bindings — but that answer is produced in the moment, not committed to a page. The data is durable. The reasoning is ephemeral.

Most knowledge bases die from the same disease: confident-sounding information that nobody can re-check slowly poisons the well until people stop trusting it. This one is built around a single principle that prevents that: **only what can be verified is allowed to stay.**

---

## Verifiability Is the Whole Game

That one principle does three jobs.

**Quality:** if you can point to where something comes from, readers can trust it. If you can't, it doesn't go in.

**Maintenance:** if something is verifiable, you can re-check it later. "The content-management abstractions live in [`OrchardCore.ContentManagement.Abstractions`](https://github.com/OrchardCMS/OrchardCore/tree/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions)" is re-verifiable by querying the source. "Modules follow a consistent skeleton — `Manifest.cs`, `Startup.cs`, `Migrations.cs`" is re-verifiable by reading any module. "The maintainer team prefers this approach" is not re-verifiable when the team changes. The first two age gracefully. The third rots silently.

**Honesty:** explicit gaps invite research. Wrong information prevents it. When a repository map marks a section as "not yet written," someone knows what's missing. When a capsule's `BOUNDARY` line says "not every module uses every file," it signals where the pattern breaks rather than filling the gap with a false universal.

### The evidence hierarchy

The hierarchy is organized around one question: can the agent go verify this right now, and go deeper if it needs to?

```mermaid
graph TD
    subgraph PRIMARY ["Primary — observations of the source"]
        L["Code in indexed repositories<br/>Git history"]
    end

    subgraph SECONDARY ["Secondary — derived from primary"]
        R["Graph content with source refs<br/>(paths, URIs, links back)"]
        E["Official docs with citations<br/>(docs.orchardcore.net, AGENTS.md, READMEs)"]
    end

    subgraph TERTIARY ["Tertiary — treat with suspicion"]
        D["Blog posts and Q&A without source links"]
        S["Synthesis derived from multiple sources"]
    end

    subgraph ANECDOTAL ["Anecdotal — cannot re-verify"]
        X["Expert recollection<br/>Intuition"]
    end

    L --> R --> E --> D --> S --> X

    classDef obs fill:#90EE90,stroke:#2E7D32,color:#000
    classDef trace fill:#81D4FA,stroke:#0277BD,color:#000
    classDef suspect fill:#FFE082,stroke:#F57C00,color:#000
    classDef fragile fill:#FFB6C1,stroke:#C62828,color:#000
    class L obs
    class R,E trace
    class D,S suspect
    class X fragile

    %% COLOR: Green = direct observation, Blue = traceable, Yellow = suspect, Red = fragile
    %% MEANING: Confidence degrades as the path back to primary sources gets longer or disappears
```
*Green: primary. Blue: secondary. Yellow: tertiary. Red: anecdotal.*

| Tier | Examples | Why this level | What to do with it |
|------|----------|----------------|-------------------|
| **Primary** | Code via RepoQL, git history, test fixtures | The source doesn't have an agenda. The agent can query, go deeper, and update. | Trust. Verify other tiers against this one. |
| **Secondary** | Graph content with source refs, `AGENTS.md`, `docs.orchardcore.net`, README files | Derived from primary sources. Path back to the original exists, but drifts over time. | Trust, but re-verify when stakes are high. |
| **Tertiary** | Blog posts, Stack Overflow answers, community summaries without citations | Someone's understanding at the time. May have been wrong then, may have drifted since. | Use as a lead for where to look, not as evidence for what's true. |
| **Anecdotal** | "Someone mentioned that…", intuition | Can't be re-verified when context changes. | Record with attribution. Accept that it has a shelf life. |

### Source criticism

Web sources are queryable but they aren't observations. They have an author with motivations. The question is always: who is saying this, and why?

A blog post comparing frameworks may exist to promote the author's preferred platform. A tutorial may have been accurate when written and silently incorrect now. An answer on a forum may have been corrected in replies nobody reads. The primary source — code — is always the tiebreaker.

---

## The Flywheel

```mermaid
graph LR
    P["Data pulled in"] --> V["Verified and cited"]
    V --> D["Unverifiable discarded"]
    D --> C["Context grows"]
    C --> J["Agent judgment improves"]
    J --> P

    classDef core fill:#81D4FA,stroke:#0277BD,color:#000
    class P,V,D,C,J core

    %% MEANING: An immune system — context growth improves the filter that protects context quality
```

Primary data is pulled in — code, git history, official documentation. It gets verified and cited: every claim traced to a source, every source assessed for credibility. What can't be verified is discarded — not filed as "unconfirmed," not softened with hedging language, removed. What lives better at its source is left there and pointed to instead. The graph doesn't need to contain everything; it needs to be able to reach everything. What survives the filter and earns its place is made accessible. Context grows.

With more context, the agent's judgment improves. It can tell when something "feels" right against everything it already knows, and when something needs to be dug into further. An agent that has already absorbed the framework's abstractions, the module skeleton, and the recipe model doesn't accept a plausible-sounding claim the way a blank agent would. It pattern-matches against a rich existing picture.

Reliability and good organization extend how much the agent can reason across. Trusted content doesn't need re-checking. Well-structured content can be retrieved at the right depth — headlines for orientation, structure for shape, full content when it matters. The agent can hold more of the system in mind because it can trust what it's holding.

This is the immune system. The verification policies decide what gets in. The growing body of reliable context makes the verification better. Each strengthens the other. Without the policies, context degrades into confident-sounding noise. Without the context, the policies have nothing to check new information against.

### What keeps the immune system healthy

**The ethos is enforced at the point of authorship.** The output style is loaded into the agent's instructions every session — not a style guide read once and forgotten. When the agent creates content, it operates under the `VerifiedOnly`, `OmitWhenUncertain`, and `PointDontDuplicate` rules regardless of topic.

**The capsule format forces clarity.** The structure (Invariant / Example / `//BOUNDARY:` / Depth) demands one idea in one sentence, grounded in one concrete case, with its limits named. If you can't write the invariant, you don't understand the concept well enough to record it. Quality filter at write time, not review time.

**Primary sources are made discoverable, not summarized.** The default is to point to where information lives in the indexed source, not to restate it. When the framework changes, it changes in one place.

**Temporal stability selects for content that doesn't rot.** Patterns over counts, contracts over implementations, principles over configurations. "Modules are composable features that plug into the framework" stays true across major versions. "The `.Abstractions` convention separates contracts from runtime" stays true as long as the convention holds — and when it changes, the graph says so. "OrchardCore has 94 modules" is false next release.

**Semantic retrieval decouples storage from discovery.** RepoQL indexes the territory semantically, so content doesn't die because it's in the wrong folder. It also queries CSV, JSON, and Parquet files as database tables, so any quantitative claims remain verifiable.

**The agent is both author and consumer.** If the agent writes something that's hard to retrieve, ambiguous, or wrong, it encounters that friction in future work. Bad content creates its own feedback signal.

**The human gates quality.** The agent doesn't operate alone. The human directs, provides context the agent can't see — why they're asking, what they've tried, history — and validates what gets recorded. The agent brings breadth, speed, and consistency; the human brings judgment and accountability.

**Corrections are invisible.** Never annotate — no strikethroughs, no "previously we said," no correction notices. Write as if the corrected version was always the truth. Edits accumulate like scars; once a document has enough of them, rewrite it as a cohesive whole. The reader should encounter clean, authoritative text — the messy history lives in git, not in the prose.

---

## The Central Tension

The system primarily stores data and reasons on demand. But some understanding is expensive to reconstruct from primary sources every time — it takes real effort to build, it connects concepts across modules and layers in ways that make relationships visible, it captures the "why" behind patterns that aren't obvious from any single source. These synthesis documents earn their place.

They are also the greatest threat to the system's integrity. A gestalt that describes a subsystem accurately drifts the moment the subsystem changes. A comparison drifts the moment either side ships a breaking release. Unlike code or git history, nobody notices when a synthesis document goes stale. It sits there looking authoritative, quietly misleading. Synthesis documents are a fertile surface for stale information and compounding hallucinations.

The rule is not "never synthesize." It's to treat synthesis the way academic papers treat claims: if you can't prove it, you can't say it. Every assertion traces to a source. Every source is assessable for credibility. Every gap is named rather than filled.

Synthesis is a liability when it restates information that has a discoverable primary source, when it offers a view that could be reached by querying directly, when it can't cite its sources, or when its maintenance cost exceeds the value of having it pre-computed. The temptation is always to add more — a document that ties complexity together feels like it's adding value. Sometimes it is. But each one is a maintenance commitment and a trust liability, and the graph works better when the data is clean and the reasoning happens fresh.

---

## The Graph Is a System, Not a Folder

Markdown files on disk are not a knowledge graph. What makes the graph work as a thinking surface is how context is layered around it: what is always present, what is loaded on demand, and what the agent can reach for when it needs something it does not currently have.

```mermaid
graph LR
    subgraph "Always present"
        OS["Output Style<br/>(essential self)"]
        CM["CLAUDE.md<br/>(situational awareness)"]
    end

    subgraph "On demand"
        SK["Skills<br/>(rehydrate expertise)"]
    end

    subgraph "Available"
        RQ["RepoQL + tools<br/>(primary sources)"]
        KG["Knowledge Graph<br/>(recorded understanding)"]
    end

    OS --> CM --> SK
    SK --> RQ
    SK --> KG

    classDef self fill:#E1BEE7,stroke:#7B1FA2,color:#000
    classDef aware fill:#90EE90,stroke:#2E7D32,color:#000
    classDef demand fill:#81D4FA,stroke:#0277BD,color:#000
    classDef available fill:#FFE082,stroke:#F57C00,color:#000
    class OS self
    class CM aware
    class SK demand
    class RQ,KG available

    %% COLOR: Purple = identity, Green = situational awareness, Blue = on-demand expertise, Yellow = content
```
*Purple: identity. Green: situational awareness. Blue: on-demand expertise. Yellow: the content itself.*

**The output style is the essential self.** Not a place for facts. This is the agent's character — how it thinks, what it values, how it approaches problems. These are dispositions, not instructions; they shape every interaction regardless of topic. Facts don't belong here because facts change. Identity doesn't.

**CLAUDE.md is situational awareness.** The mental map. What the graph contains, what is indexed and reachable, what vocabulary to expect, what tools apply. Over time it also accumulates earned pitfalls — not theoretical risks, but things that have actually gone wrong repeatedly. Battle scars, not predictions.

**Skills rehydrate expertise on demand.** The agent cannot hold every procedure in active context. Skills are compressed expertise that can be loaded when the work demands it and released when it does not. If a recurring procedure earns its place — a document-authoring routine, a research stance — it lives under `.claude/skills/`.

**Tools connect to primary sources.** RepoQL is cognitive extension. It discovers at the right depth (headline, structure, content), treats structured data as queryable tables, and reaches into any indexed repository. Without it, the graph content cannot be verified against the source it describes.

The layering is load-bearing. The output style without situational awareness means the agent has identity but no map. Situational awareness without tools means the agent knows what exists but can't reach it. Tools without the trust discipline from the output style means the agent finds things but records them poorly. Each layer depends on the others.

---

## Where It Breaks

**Becoming a shared folder.** The biggest risk. If the graph gets treated as a place to dump unstructured information — files dropped in without the evidence hierarchy or the capsule format — quality degrades rapidly. When something is problematic, the better answer is often omission, especially when the data lives in the indexed source and can be queried there. A graph full of unverified, unsourced, unstructured content is worse than an empty one, because it looks like it has answers.

**Synthesis drift.** Synthesis documents that go stale without anyone noticing. Every synthesis document is a maintenance commitment. The more there are, the larger the surface area for stale information and compounding errors. The ratio to aim for: many pointers to the source, few synthesis documents, each earning its place.

**Scope creep into code territory.** The graph's value is in the map, not in a competing copy of the territory. Drifting toward writing code, importing vendored source files, or restating implementation belongs in the repository, not in the graph. The exception — scripts that wrangle structured data in the graph or generate documents from it — is tooling for the map, not code that ships.

**Tool dependency.** RepoQL makes discovery work. The output style makes the agent effective. Without the tooling that makes content discoverable and verifiable, this is just a folder of markdown files.
