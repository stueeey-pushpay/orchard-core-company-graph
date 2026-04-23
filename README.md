---
description: Repository README — what Orchard Core is, how it fits together at a high level, and how this knowledge graph maps it
tags: [readme, orchardcore, overview, architecture]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Orchard Core Knowledge Graph

This repository is a **map** of the [Orchard Core](https://github.com/OrchardCMS/OrchardCore) framework and CMS — a companion structure of concept capsules, runtime flow documents, and a terminology glossary, each cross-linked back to the source line it describes. The territory lives in the OC source repositories; we record here.

**How to use this repo**:
- Start with this README for the high-level shape.
- Browse [`terminology.md`](./terminology.md) when a word doesn't mean what you expect.
- Read a [concept capsule](./repositories/OrchardCore/concepts/) (in `repositories/OrchardCore/concepts/`) when you want the *what* of a primitive.
- Read a [flow document](./repositories/OrchardCore/flows/) (in `repositories/OrchardCore/flows/`) when you want the *what-happens-when*.
- Read [`how-it-works.md`](./how-it-works.md) for the graph's own operating principles.
- Read [`CLAUDE.md`](./CLAUDE.md) for agent situational awareness.

Every claim here is verifiable against indexed source, accessible via RepoQL. Broken GitHub links are a useful signal — they mean the source has moved and the claim needs re-checking.

---

## What is Orchard Core?

Orchard Core is a **modular, multi-tenant ASP.NET Core framework** that ships alongside a content-management system built on top of itself. The framework and the CMS are not two products; the CMS is what you get when you compose the content-management modules into the framework's host. Every CMS feature is a module; every module is a feature toggle.

Three things make Orchard Core distinctive:

**Multi-tenancy is a first-class primitive.** One OS process runs many logically-isolated tenants, each with its own service container, request pipeline, enabled features, migration state, database (or schema, or table prefix), URL, and theme. Tenants are built lazily on the first request that hits them and cached until released.

**Composition happens through features, not assemblies.** A module is a .NET assembly that declares one or more *features*. Features have dependencies on other features, their own `IStartup`, their own migrations. Enabling a feature registers its services into the tenant container. This is how the same code produces a headless JSON API for one tenant and a full CMS for another — same modules, different feature sets.

**Content is data-shaped composition.** Content types are defined at runtime from a palette of parts (reusable behaviours like Title, Autoroute, List) and fields (typed data slots). Content items are JSON documents that reference parts and fields, stored in YesSql with queryable index projections computed at every commit. There are no Entity Framework migrations for user-defined types; you can define new types through a recipe or the admin UI, and they materialise as part of the content model without a schema change.

## How it fits together

### The host, the tenants, and the shells

One ASP.NET Core process runs the **host pipeline**. Early middleware (`ModularTenantContainerMiddleware`) matches each incoming request to a tenant, looks up or builds that tenant's **shell** (its service container and middleware pipeline), opens a **shell scope**, and delegates the request to the tenant's pipeline.

```mermaid
flowchart TB
    Host["ASP.NET Core host<br/>(one process)"]
    Match["ModularTenantContainerMiddleware<br/>(match request → tenant)"]

    subgraph Tenant1["Tenant A"]
        direction TB
        T1Container["Container<br/>(feature services)"]
        T1Pipeline["Middleware pipeline<br/>(per enabled feature)"]
        T1DB[("Database A<br/>or schema/prefix")]
    end

    subgraph Tenant2["Tenant B"]
        direction TB
        T2Container["Container<br/>(feature services)"]
        T2Pipeline["Middleware pipeline<br/>(per enabled feature)"]
        T2DB[("Database B")]
    end

    subgraph TenantN["Tenant ..."]
        direction TB
        TNContainer["Container"]
        TNPipeline["Pipeline"]
    end

    Host --> Match
    Match -->|"host A example"| Tenant1
    Match -->|"host B example"| Tenant2
    Match -->|"prefix /other"| TenantN

    T1Container --> T1Pipeline
    T1Pipeline --> T1DB
    T2Container --> T2Pipeline
    T2Pipeline --> T2DB

    %% MEANING: Isolation is at the tenant boundary. One misbehaving tenant does not affect another.
    %% GOTCHA: Building a tenant's shell is lazy — first request pays the cost.
```

Each tenant is described by its **shell settings** (name, URL, database config) and **shell descriptor** (enabled features). From these, a **shell context** is built — a cached `IServiceProvider` and pipeline. A per-request **shell scope** wraps that container so scoped services (including the YesSql `ISession`) have a well-defined lifetime.

Detail: [`Tenant` concept](./repositories/OrchardCore/concepts/Tenant.md), [Shell Activation Flow](./repositories/OrchardCore/flows/shell-activation.md).

---

### Modules and features compose the tenant

A tenant's container is not hard-coded. It is **composed** from the features its descriptor names. Each feature contributes services via an `IStartup`. Features can depend on other features; the composition strategy resolves the dependency graph before invoking startups.

```mermaid
flowchart LR
    subgraph Modules["Modules on disk"]
        direction TB
        ModContents["OrchardCore.Contents<br/>(feature: Contents)"]
        ModLists["OrchardCore.Lists<br/>(feature: Lists)"]
        ModMedia["OrchardCore.Media<br/>(features: Media, Media.Cache, ...)"]
        ModWorkflows["OrchardCore.Workflows<br/>(features: Workflows, Workflows.Http, ...)"]
        ModCustom["Your module<br/>(feature: YourFeature)"]
    end

    Descriptor["ShellDescriptor<br/>(the enabled feature list)"]
    Compose["ICompositionStrategy<br/>→ ShellBlueprint"]
    Container["Tenant IServiceProvider<br/>(only enabled features)"]

    ModContents -.enabled.-> Descriptor
    ModLists -.enabled.-> Descriptor
    ModMedia -.enabled.-> Descriptor
    ModWorkflows -.enabled.-> Descriptor
    ModCustom -.not enabled.-> Descriptor

    Descriptor --> Compose
    Compose --> Container

    %% MEANING: Features — not modules — are the toggleable unit. One module can ship several.
    %% GOTCHA: Toggling a feature releases the shell context and rebuilds on the next request.
```

**Themes are just modules** with a specific role — shipping shape templates, alternate placements, and layout. One theme is active per tenant.

Detail: [`Module`](./repositories/OrchardCore/concepts/Module.md), [`Feature`](./repositories/OrchardCore/concepts/Feature.md), [`Theme`](./repositories/OrchardCore/concepts/Theme.md).

---

### Content is composed from types, parts, and fields

Content in Orchard Core is not stored as rows in tables mapped from C# classes. Content **types** are defined at runtime — you say "a `BlogPost` has a `TitlePart`, an `AutoroutePart`, and a custom text field called `Summary`" — and that definition becomes a schema without any code generation.

```mermaid
flowchart TB
    subgraph Schema["Schema side (ContentDefinitionManager)"]
        direction TB
        Type["ContentType<br/>e.g. BlogPost"]
        PartA["ContentPart<br/>e.g. TitlePart"]
        PartB["ContentPart<br/>e.g. AutoroutePart"]
        FieldA["ContentField<br/>e.g. TextField 'Summary'"]

        Type --> PartA
        Type --> PartB
        Type --> FieldA
    end

    subgraph Instance["Instance side"]
        Item["ContentItem<br/>(JSON document)"]
    end

    subgraph Persistence["Persistence (YesSql)"]
        direction TB
        Doc[("documents table<br/>— the JSON")]
        Indexes[("index tables<br/>— projections<br/>from the JSON")]
        External[("External search<br/>— Lucene / AzureAI")]
    end

    Type -.shape.-> Item
    Item --> Doc
    Doc -->|"projected via<br/>IndexProvider.Describe"| Indexes
    Doc -->|"deferred task<br/>after commit"| External

    %% MEANING: Types are definitions. Items are documents. Indexes are projections. Never the other way round.
    %% GOTCHA: Changing an index provider is cheap — rebuild projects everything. Changing stored documents is not.
```

Saving a content item runs through a **handler chain** with paired `Xxxing`/`Xxxed` events (Creating/Created, Publishing/Published, etc.) wrapping a YesSql `SaveAsync`. The actual commit — and all index projection — happens at **shell scope dispose**, so every write is transactional at the request level.

Detail: [`ContentItem`](./repositories/OrchardCore/concepts/ContentItem.md), [`ContentType`](./repositories/OrchardCore/concepts/ContentType.md), [`ContentPart`](./repositories/OrchardCore/concepts/ContentPart.md), [`ContentField`](./repositories/OrchardCore/concepts/ContentField.md), [Content Save Flow](./repositories/OrchardCore/flows/content-save.md).

---

### Display decouples what from where from how

When a content item renders, three concerns are deliberately separated:

- **Drivers** (components per-part, per-field, per-type) produce **shapes** — dynamic view-model objects.
- **Placement** rules (from `placement.json` files, which themes can override) decide *where* each shape lands: which zone, which position, which alternates, which wrappers.
- **Templates** (`.cshtml` or `.liquid` files in the active theme's shape table) render each shape into HTML.

```mermaid
flowchart LR
    Item["ContentItem"]
    Drivers["Drivers<br/>(content / part / field)"]
    Shapes["Shape tree<br/>(root + zones + children)"]
    Placement["Placement rules<br/>(placement.json + resolvers)"]
    Templates["Theme shape table<br/>(.cshtml / .liquid)"]
    Html["HTML response"]

    Item -->|"BuildDisplayAsync"| Drivers
    Drivers -->|"return ShapeResults"| Shapes
    Placement -->|"position shapes<br/>into zones"| Shapes
    Shapes -->|"IHtmlDisplay.ExecuteAsync"| Templates
    Templates --> Html

    %% MEANING: Three axes of override — change a driver (what renders), change placement (where), change a template (how).
    %% GOTCHA: Alternates let a theme provide a more-specific template for Content_Summary__BlogPost without touching the driver or the base template.
```

This is why the same `BlogPost` content item can render one way on the public site (`Detail` display type), another in a feed (`Summary`), another in an admin list (`SummaryAdmin`), and again differently in a preview — without any driver change.

Detail: [`Shape`](./repositories/OrchardCore/concepts/Shape.md), [`DisplayDriver`](./repositories/OrchardCore/concepts/DisplayDriver.md), [`Placement`](./repositories/OrchardCore/concepts/Placement.md), [Display Pipeline Flow](./repositories/OrchardCore/flows/display-pipeline.md).

---

### Automation runs through workflows

Events in Orchard Core — content published, HTTP route matched, timer fired, signal raised — can dispatch through the **workflow manager**, which fans out to every workflow type whose start activity matches and every halted workflow instance whose blocking activity matches. The graph walks, activities produce outcomes, outcomes drive transitions. When an event activity is reached, the workflow halts and persists state; when the matching event fires later, it resumes from exactly that point.

```mermaid
flowchart TB
    Event["Event fires<br/>(ContentPublished, HTTP route,<br/>timer, signal)"]:::trigger
    Manager["WorkflowManager<br/>dispatches"]

    Event --> Manager

    Manager -->|"start-activity<br/>matches"| StartNew["Start new instance<br/>(from WorkflowType)"]
    Manager -->|"blocking-activity<br/>matches"| Resume["Resume halted instance<br/>(WorkflowInstance)"]

    StartNew --> Walk["Walk activity graph<br/>outcomes → transitions"]
    Resume --> Walk

    Walk --> Gate{"Next activity<br/>is an event?"}
    Gate -->|"no — keep<br/>walking"| Walk
    Gate -->|"yes"| Halt[("Halt + persist<br/>instance state")]:::waiting

    Halt -.awaits next event.-> Event

    classDef trigger fill:#81D4FA,stroke:#0277BD,color:#000
    classDef waiting fill:#FFE082,stroke:#F57C00,color:#000

    %% MEANING: Events both ignite new workflows and resume halted ones. A halted instance is state waiting for its next event.
    %% COLOR: Blue = external trigger (event); amber = persisted waiting state (halt). The dotted edge closes the feedback loop between the two.
    %% GOTCHA: One event dispatch can start several new workflows AND resume several halted instances in the same pass.
```

*Blue marks the external trigger, amber marks the persisted waiting state; the dotted edge closes the loop between them.*

Detail: [`Workflow`](./repositories/OrchardCore/concepts/Workflow.md), [Workflow Execution Flow](./repositories/OrchardCore/flows/workflow-execution.md).

---

## Navigate this graph

| Document | What it gives you |
|---|---|
| [`terminology.md`](./terminology.md) | Vocabulary — same-word-different-meaning disambiguation |
| [`repositories/OrchardCore/repository-map.md`](./repositories/OrchardCore/repository-map.md) | Annotated tour of the OC source layout |
| [`repositories/OrchardCore/concepts/`](./repositories/OrchardCore/concepts/) | 17 primitive concept capsules (Tenant, Module, Feature, ContentItem, Shape, Placement, Migration, Recipe, Workflow, YesSql, …) |
| [`repositories/OrchardCore/flows/`](./repositories/OrchardCore/flows/) | 4 runtime-sequence documents (display pipeline, shell activation, content save, workflow execution) |
| [`how-it-works.md`](./how-it-works.md) | Why this graph looks the way it does — verifiability, evidence hierarchy, source criticism, the flywheel |
| [`CLAUDE.md`](./CLAUDE.md) | Agent situational awareness |

For unindexed or deeper Orchard Core territory — other OC repositories (`OrchardCore.Commerce`, `OrchardCoreContrib.*`, themes, samples) — see CLAUDE.md for the currently-indexed set.

*This is a map, not the territory. When a map diverges from the terrain, it's time to re-survey.*
