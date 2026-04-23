---
description: The essential essence of Orchard Core — what makes it THIS thing, not everything about it. One page to re-hydrate understanding.
tags: [gestalt, orchardcore, mental-model, framework, cms]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Orchard Core — Gestalt

**What it is**: A modular, multi-tenant ASP.NET Core framework. The CMS ships with it but is built from the same module system that any consumer uses — there is no "framework and CMS" duality, only a framework and a particular set of enabled features.

**Why it exists**: Orchard 1.x's content model — types composed from parts and fields at runtime, display decoupled across drivers and placement — survives the re-platform onto ASP.NET Core. Orchard Core is that heritage, natively multi-tenant, with YesSql replacing the custom ORM and Liquid replacing Tokens as the primary templating language.

**Where it fits**: Decorates an ASP.NET Core host with tenancy, feature composition, content management, display, and automation. Consumers write modules; Orchard Core runs them.

---

## The layer cake

Each layer assumes the one below:

```
          Workflow engine       ← events → graph of activities with persisted state
          Display pipeline      ← items → drivers → shapes → placement → theme templates
          Content model         ← types composed from parts+fields; items as JSON documents
          Persistence           ← YesSql documents + index projections (recomputed on commit)
          Feature composition   ← enabled features → tenant container + middleware pipeline
          Shell (tenant)        ← isolated IServiceProvider, pipeline, migration state
          ASP.NET Core host     ← one OS process serving many shells
```

The layers are composable: a tenant that enables only the framework features gets modular multi-tenancy without a CMS; one that enables the content-management features gets the CMS.

---

## Key concepts that unlock understanding

### The tenant boundary is the isolation axis
One host process runs N tenants. Each tenant has its own `IServiceProvider`, its own middleware pipeline, its own migration state, its own database (or schema/prefix), its own active theme. Tenants are built lazily on the first request that hits them and cached until released. **If your code crosses the tenant boundary without meaning to, that's a bug.**

### Features — not modules — are the toggleable unit
A module is a .NET assembly containing one or more *features*. Features have their own dependencies, `IStartup`, and migrations. Enabling a feature registers its services into the tenant container; disabling removes them. Toggling forces a shell-context rebuild on the next request. The module is the on-disk container; the feature is the runtime switch.

### Content is composed, not coded
Content types are defined at runtime — `BlogPost = TitlePart + AutoroutePart + Summary:TextField` — and the definition lives in a document, not in a schema migration. Content items are JSON documents. Queryable columns are *projections* computed from documents by registered `IndexProvider<T>` implementations at every commit. **An index never contains data not derivable from its source documents.**

### Display is decoupled across three axes
**Drivers** decide *what* to render (producing shapes as view models). **Placement rules** decide *where* to render (which zone, which position, which alternates). **Templates** (in the active theme's shape table) decide *how* to render (the Razor or Liquid that emits HTML). Any of the three can be overridden independently — a module can add a driver, a theme can override placement, another module can ship a more-specific alternate template — and the others carry on unchanged.

### Request = scope = transaction
The per-request `ShellScope` is the unit-of-work boundary. Scoped services (including the YesSql `ISession`) are created at scope open and disposed at scope close. The session commits at `BeforeDisposeAsync`. Every write inside the request is staged; either all of it commits or none of it does. Deferred tasks (external search indexing, etc.) run *after* commit, in a fresh scope.

---

## Constraints that shape decisions

- **Multi-tenancy is assumed everywhere.** Framework-level code that's not tenant-aware is almost always wrong.
- **Shell rebuild is not free.** Feature toggles release the shell context and rebuild on the next request. Avoid toggles as runtime control flow.
- **Projections recompute on every commit.** Index-provider `Map` runs at each save. The invariant "index matches document" is structural, not eventual.
- **Migrations are forward-only.** There is no `DownFrom` — only `Create` and `UpdateFromN`. Schema evolution is a one-way ratchet.
- **Recipes are not idempotent by default.** Running a recipe twice may double-apply its steps. Some step handlers are idempotent; treat the general case as "runs once".
- **Only Create / Publish / Unpublish / Remove honour handler cancel.** `UpdateAsync` and `SaveDraftAsync` ignore `context.Cancel`. Handlers cannot veto every operation.
- **External search is eventually consistent.** `IndexingContentHandler` defers external-index updates to post-commit tasks. YesSql projections are current; Lucene/Elasticsearch/AzureAI catches up after.
- **Events fan out.** `IWorkflowManager.TriggerEventAsync` dispatches to every type whose start activity matches *and* every halted instance whose blocking activity matches. Correlation ids and singleton/exclusive flags are the only filters.

---

## What Orchard Core does NOT do

- **Own an ORM for user types.** YesSql with index projections replaces entity-class-to-table mapping.
- **Force a schema change for a new content type.** Content definitions are data; adding a type is not a DB migration.
- **Own authentication primitives.** Delegates to ASP.NET Core Identity and standard ASP.NET Core auth handlers.
- **Scale tenants across multiple processes out of the box.** Single-process tenancy with distributed-lock primitives for HA scenarios, not a cluster-level scheduler.
- **Give you one monolithic CMS to configure.** Every CMS feature is a module you can omit.

---

## Deeper

- [Repository map](./repository-map.md) — annotated source layout
- [Concept capsules](./concepts/) — Tenant, Module, Feature, ContentItem, Shape, Placement, Migration, Recipe, Workflow, YesSql, … (17 primitives)
- [Runtime flows](./flows/) — display pipeline, shell activation, content save, workflow execution
- [Terminology](../../terminology.md) — vocabulary glossary
- [How this graph works](../../how-it-works.md) — verifiability, evidence hierarchy, the flywheel

*Understand the layer cake and the tenant boundary, and most of the rest is derivable.*
