---
description: Vocabulary translation for Orchard Core — same-word-different-meaning disambiguation, with cross-links to concept capsules and flows
tags: [terminology, glossary, orchardcore, reference]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Orchard Core Terminology

Comprehensive glossary of terms that mean something specific in Orchard Core — either because common English, ASP.NET, or .NET community usage would mislead a reader, or because the term is a framework primitive with its own audit-traceable definition.

**Purpose**: disambiguation, onboarding, and cross-reference. The gist, not the depth. For depth, follow the link to the concept capsule or flow doc.

**Scope**: Orchard Core (the framework and CMS) and the OrchardCoreContrib ecosystem where terms diverge. Orchard 1.x heritage terms are flagged but not the primary target.

---

## Tenancy & Host

**Tenant** — A logical isolated environment within a single OC host: own database (or schema/prefix), own enabled features, own content, own URL prefix/host. Has a lifecycle: Uninitialized → Initializing → Running (or Disabled, Invalid). See [Tenant](repositories/OrchardCore/concepts/Tenant.md).

**Shell** — The runtime side of a tenant. Same entity as "tenant" from different angles: "tenant" is the configuration and state, "shell" is the active container + pipeline serving requests.

**Shell context** ([`ShellContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Builders/ShellContext.cs#L9-L393)) — The built runtime for a shell: `Settings`, `Blueprint`, `ServiceProvider`, `Pipeline`. Cached across requests; released (disposed and rebuilt) when feature/settings changes require it.

**Shell scope** ([`ShellScope`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L12-L611)) — The per-request wrapper around the shell's `IServiceProvider`. Scoped services (including `ISession`) live for the scope's lifetime. Owns commit/rollback and deferred-task execution at dispose.

**Shell settings** ([`ShellSettings`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/ShellSettings.cs#L14-L199)) — Persistent configuration: name, request URL prefix/host, database provider, table prefix, state.

**Shell descriptor** ([`ShellDescriptor`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Descriptor/Models/ShellDescriptor.cs#L8-L24)) — The resolved list of enabled `ShellFeature`s with a serial number. Persisted per tenant; drives which features are composed into the container.

**Shell blueprint** ([`ShellBlueprint`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Builders/Models/ShellBlueprint.cs#L11-L17)) — The type-to-feature map computed by [`ICompositionStrategy`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Builders/ICompositionStrategy.cs#L9-L16) from a `ShellDescriptor`. Tells [`IShellContainerFactory`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Builders/IShellContainerFactory.cs#L5-L8) which services to register.

**Shell host** ([`IShellHost`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/IShellHost.cs#L7-L78) / [`ShellHost`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Shell/ShellHost.cs#L16-L551)) — The application-singleton that creates, caches, releases, and resolves shell contexts per request.

**Setup** — The first-time initialization of a tenant: running a setup recipe, transitioning state from Uninitialized to Running. Driven by [`ISetupService.SetupAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Setup.Abstractions/Services/ISetupService.cs#L12-L30). Distinct from **activation** (see below).

**Activation** — The per-tenant lazy bootstrap on the first request serving it: firing [`IModularTenantEvents`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/IModularTenantEvents.cs#L5-L12)`.ActivatingAsync`/`ActivatedAsync`, running pending migrations, building the pipeline. Happens every cold start; setup happens once. See [Shell Activation Flow](repositories/OrchardCore/flows/shell-activation.md).

---

## Modules, Features, Themes

**Module** — A .NET assembly that ships one or more OC features, declared via a `ModuleAttribute` on `Manifest.cs`. A module is a container, not a unit of toggling — features inside it are what get enabled per tenant. Discovered by `IExtensionManager` at host startup. See [Module](repositories/OrchardCore/concepts/Module.md).

**Feature** — A toggleable unit of functionality inside a module. Has its own id, dependencies on other features, `IStartup` contributions, and migration lifecycle. Enabling a feature registers its services into a tenant container and its middleware into the tenant pipeline. *Not* a "feature flag" in the LaunchDarkly/GrowthBook sense. See [Feature](repositories/OrchardCore/concepts/Feature.md).

**Theme** ([`IThemeExtensionInfo`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Extensions/IThemeExtensionInfo.cs#L5-L8)) — A specialised module that provides rendering overrides: shape templates, alternate placements, layout. One theme is active per tenant at a time. Themes compose via MSBuild import targets into the CMS host. See [Theme](repositories/OrchardCore/concepts/Theme.md).

**Extension** ([`IExtensionInfo`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Extensions/IExtensionInfo.cs#L5-L31)) — The abstraction that covers both modules and themes. Modules and themes both ship as assemblies with a manifest, discovered by `IExtensionManager`. A theme is an extension where [`ExtensionInfoExtensions.IsTheme`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Extensions/ExtensionInfoExtensions.cs#L6-L14) returns true.

**Manifest** (`Manifest.cs`, [`ModuleAttribute`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/Manifest/ModuleAttribute.cs#L12-L329)) — The declarative marker that says "this assembly is an OC module" and lists its features, dependencies, author, tags. Module discovery reads these attributes.

**IStartup** / **StartupBase** / **IAsyncStartup** — The per-feature hook into container + pipeline composition. Each feature can ship one or more [`IStartup`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/IStartup.cs#L11-L37) implementations that register services and configure middleware; they fire during `CreateDescribedContextAsync` and pipeline build. See also [`StartupBase`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/StartupBase.cs#L7-L27) and [`IAsyncStartup`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/IAsyncStartup.cs#L9-L18).

**IModularTenantEvents** — The hook into shell lifecycle: `ActivatingAsync`, `ActivatedAsync`, `TerminatingAsync`, `TerminatedAsync`, `RemovingAsync`. One of the events invoked during shell activation. [`AutomaticDataMigrations`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data/Migration/AutomaticDataMigrations.cs#L11-L49) is a framework-shipped implementation.

---

## Content Model

**Content item** ([`ContentItem`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/ContentItem.cs#L8-L80)) — An instance of content: a JSON document with an id, version, content-type name, and a bag of parts. The unit that gets displayed, saved, published, versioned. See [ContentItem](repositories/OrchardCore/concepts/ContentItem.md).

**Content type** ([`ContentTypeDefinition`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Metadata/Models/ContentTypeDefinition.cs#L6-L45)) — A schema declaration: a named type with a list of parts. Defined in [`ContentDefinitionManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/ContentDefinitionManager.cs#L13-L458). Examples: `BlogPost`, `Page`, `Menu`. See [ContentType](repositories/OrchardCore/concepts/ContentType.md).

**Content part** ([`ContentPart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/ContentPart.cs#L3)) — A reusable bundle of fields and behaviour attached to a content item. Examples: `TitlePart`, `AutoroutePart`, `ListPart`. See [ContentPart](repositories/OrchardCore/concepts/ContentPart.md).

**Content field** ([`ContentField`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/ContentField.cs#L3)) — A typed slot of data on a part (or a dynamic part). Examples: `TextField`, `NumericField`, `MediaField`, `ContentPickerField`. See [ContentField](repositories/OrchardCore/concepts/ContentField.md).

**Content definition** — The umbrella term for `ContentTypeDefinition` + [`ContentPartDefinition`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Metadata/Models/ContentPartDefinition.cs#L5-L27) + [`ContentFieldDefinition`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Metadata/Models/ContentFieldDefinition.cs#L3-L11) — the schema side of content.

**Stereotype** — A "kind-of-content" hint on a `ContentTypeDefinition` (e.g. `"Widget"`, `"Menu"`, `"MenuItem"`). Used during display to pick the root shape type — `Widget` stereotype items render as `Widget` shapes, not `Content` shapes.

**Display type** — A named render purpose. [`OrchardCoreConstants.DisplayType`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/OrchardCoreConstants.cs#L87-L96) declares four: `Detail` (default), `Summary`, `DetailAdmin`, `SummaryAdmin`. `Thumbnail` is a widely-used convention in driver code (deployment steps, admin options) but is not in the constants file. Display type drives shape-type suffixing (`Content_Summary`) and alternates.

**Versioning terms** — `Latest` (the most recent version), `Published` (the version currently served), `Draft` (Latest but not Published), `ContentItemId` (stable across versions), `ContentItemVersionId` (unique per version). A content item can have one Published and one Latest; restore and clone produce new versions.

**Heritage terms (Orchard 1.x)** — `Dynamic Content` → `ContentItem`; `Content record` → YesSql document + indexes. OC preserves parts+fields composition from 1.x.

---

## Display System

**Shape** — A dynamic view-model object with metadata (type, display type, alternates, wrappers, position) that gets rendered by a template resolved from the theme's shape table. Produced by display drivers during the display pipeline; positioned into zones by placement rules; rendered to HTML by [`IHtmlDisplay`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Implementation/IHtmlDisplay.cs#L8-L11). See [Shape](repositories/OrchardCore/concepts/Shape.md).

**Shape type** — The string name identifying a shape (`Content`, `TitlePart`, `BlogPost_Summary`). Matched against the theme's `ShapeTable` to find bindings.

**Shape table** ([`ShapeTable`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/ShapeTable.cs#L3-L13)) — Theme-scoped dictionary of shape-type → `ShapeBinding`. Built by discovering `.cshtml`/`.liquid` files and [`IShapeAttributeProvider`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/IShapeAttributeProvider.cs#L8-L9) methods in the active theme and its parent themes, plus modules.

**Shape binding** ([`ShapeBinding`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/FeatureShapeDescriptor.cs#L196-L201)) — One entry in the shape table: a shape type plus a way to render it (usually a Razor or Liquid template).

**Zone** — A named slot inside a shape that can hold other shapes. The layout shape has zones like `Header`, `Content`, `Footer`. A content item shape has a `ContentZone` with sub-zones per placement.

**Layout** — The top-level shape for a page: the `Layout` shape from the theme, populated with zones and sub-shapes by the display pipeline.

**Display driver** ([`IDisplayDriver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Handlers/IDisplayDriver.cs#L5-L13), [`IContentPartDisplayDriver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/IContentPartDisplayDriver.cs#L7-L12), [`IContentFieldDisplayDriver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/IContentFieldDisplayDriver.cs#L7-L12)) — Per-part/field/content-item handlers that produce shapes during display. They return `IDisplayResult`s which get applied to the root shape's zones. See [DisplayDriver](repositories/OrchardCore/concepts/DisplayDriver.md).

**Placement** — The rule system that decides where a driver's shape lands: which zone, what alternates, what wrappers, what position. Driven by `placement.json` files and [`IShapePlacementProvider`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/IShapePlacementProvider.cs#L8-L16)s. See [Placement](repositories/OrchardCore/concepts/Placement.md).

**Placement info** ([`PlacementInfo`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/PlacementInfo.cs#L6-L487)) — The resolved placement result: `Location`, `Alternates`, `Wrappers`, `ShapeType`, plus positioning (`Position`, `Group`, `Tab`, `Card`, `Column`).

**Placement node** ([`PlacementNode`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/ShapePlacementStrategy/PlacementFile.cs#L7-L29)) — A row in a `placement.json` file: the match criteria (`DisplayType`, `Differentiator`, `Filters`) plus the instructions to apply.

**Alternate** — A more-specific template name. If `TitlePart` is being rendered for a `BlogPost` in `Summary` display, alternates like `TitlePart__BlogPost` or `TitlePart_Summary__BlogPost` let the theme ship a more specific template. Resolution walks most-specific-first through a chain of `__`-delimited segments.

**Wrapper** — A shape type that wraps another shape's rendered HTML. Used to add framing without modifying the inner template. Wrappers are applied sequentially then cleared to prevent re-render.

**Differentiator** — A string that distinguishes multiple instances of the same shape type on one content item (e.g. a part name when a content type has two parts of the same type). Feeds into placement matching and alternates.

**Display pipeline** — The end-to-end process `ContentItem → drivers → shapes → placement → render → HTML`. See [Display Pipeline Flow](repositories/OrchardCore/flows/display-pipeline.md).

---

## Data & Persistence

**YesSql** — The document-database abstraction layered over SQL (SQLite, SQL Server, MySQL, PostgreSQL). Stores app objects as JSON documents, projects queryable columns into index tables. **External NuGet package**, not an OC project — OC consumes it and wires it into the shell scope. See [YesSql](repositories/OrchardCore/concepts/YesSql.md).

**Store** (YesSql's `IStore`) — YesSql's singleton factory for sessions. One per tenant; built during container composition.

**Session** (YesSql's `ISession`) — YesSql's unit-of-work. Saves are staged; commit happens at `SaveChangesAsync`, which OC wires to `ShellScope.BeforeDisposeAsync` via `RegisterBeforeDispose`.

**Document** — A JSON-serialized object persisted in YesSql's document table. Content items, workflows, recipes-in-flight, settings — all are documents.

**Index** (YesSql's `MapIndex`, `ReduceIndex`) — A projection of documents into queryable columns via an `IndexProvider<T>.Describe`. NOT a DB index in the B-tree sense (though the columns typically are indexed). OC-shipped examples: `ContentItemIndex`, `AutoroutePartIndex`, `AliasPartIndex`, `ContentPickerFieldIndex`. An index **never contains data not derivable from its source documents** — rebuilt at every commit.

**Index provider** — Registration of an index type to the store/session. YesSql's `IIndexProvider` is for store-level registration (one per app); OC adds its own `IScopedIndexProvider` for per-scope registration via DI.

**Document store** ([`IDocumentStore`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.Abstractions/Documents/IDocumentStore.cs#L7-L46)) — A higher-level abstraction over `ISession` for mutable/immutable documents with caching. `DocumentStore.CommitAsync` is what `ShellScope.BeforeDisposeAsync` calls to flush pending writes.

**Content manager session** ([`IContentManagerSession`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/IContentManagerSession.cs#L3-L12), [`DefaultContentManagerSession`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManagerSession.cs#L3-L55)) — A per-scope identity-map cache: the same `ContentItem` object is returned for repeated loads in one scope. Distinct from YesSql's `ISession`.

---

## Migration & Setup

**Migration** ([`DataMigration`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql.Abstractions/DataMigration.cs#L23-L27), [`IDataMigration`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql.Abstractions/IDataMigration.cs#L9-L16)) — A per-feature schema-evolution class with `Create`/`CreateAsync` and `UpdateFromN`/`UpdateFromNAsync` methods discovered by reflection and run sequentially. Forward-only. See [Migration](repositories/OrchardCore/concepts/Migration.md).

**Data migration record** ([`DataMigrationRecord`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data/Migration/Records/DataMigrationRecord.cs#L6-L25)) — A per-tenant document storing the last-applied version per migration class. Consulted at activation to decide which `UpdateFromN` methods to run.

**Data migration manager** ([`IDataMigrationManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.Abstractions/IDataMigrationManager.cs#L6-L29)) — Orchestrates migration discovery and execution. `UpdateAllFeaturesAsync` runs all pending; `AutomaticDataMigrations` (an `IModularTenantEvents`) triggers it on shell activation.

**Schema builder** (YesSql's `ISchemaBuilder`) — DDL-emitting helper: `CreateMapIndexTable`, `AlterTable`, `CreateSchema`, etc. Feature migrations use it to shape their index tables. ⚠️ Do not confuse with `OrchardCore.Apis.GraphQL.ISchemaBuilder`, an unrelated GraphQL-schema builder.

**Recipe** — A declarative JSON manifest of ordered setup steps (feature enablement, content type definitions, seed content, theme selection, settings) applied to a tenant. Each step is dispatched to its registered `IRecipeStepHandler` by name. Used for first-time setup, imports, and reusable bootstrapping. Not incremental — re-running a recipe re-applies its steps. See [Recipe](repositories/OrchardCore/concepts/Recipe.md).

**Recipe descriptor** ([`RecipeDescriptor`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Recipes.Abstractions/Models/RecipeDescriptor.cs#L5-L26)) — Recipe metadata: `Name`, `DisplayName`, `Author`, `Version`, `Categories`, `Tags`, `BasePath`, `RecipeFileInfo`, `IsSetupRecipe`.

**Recipe step handler** ([`IRecipeStepHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Recipes.Abstractions/Services/IRecipeStepHandler.cs#L9-L16)) — One handler per step type (Content, Feature, Theme, Settings, Migration, …) that interprets a step in a recipe JSON file.

**Recipe harvester** ([`IRecipeHarvester`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Recipes.Abstractions/Services/IRecipeHarvester.cs#L5-L11)) — Discovers recipes from module/theme/application directories.

**Recipe executor** ([`IRecipeExecutor`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Recipes.Abstractions/Services/IRecipeExecutor.cs#L5-L8)) — Runs a recipe by iterating steps and dispatching to handlers by name.

**Setup context** ([`SetupContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Setup.Abstractions/Services/SetupContext.cs#L9-L35)) — The payload passed to `ISetupService.SetupAsync`: shell settings, enabled features, selected recipe, admin user info, errors collector.

---

## Automation — Workflows

**Workflow** — A graph of connected activities that runs in response to events, persists state, and can block waiting for further events. See [Workflow](repositories/OrchardCore/concepts/Workflow.md).

**Workflow type** ([`WorkflowType`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/WorkflowType.cs#L8-L56)) — The definition: graph, activity configs, start activity, flags (`IsSingleton`, `DeleteFinishedWorkflows`). Edited in the admin.

**Workflow instance** ([`Workflow`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/Workflow.cs#L8-L54)) — A persisted execution record with `WorkflowId`, `WorkflowTypeId`, `CorrelationId`, `Status` (the `WorkflowStatus` enum), `State` (a `JsonObject` holding the serialised execution context), and `BlockingActivities`. The in-memory execution state (Input, Output, Properties, ExecutedActivities, LastResult, per-activity state) lives on `WorkflowExecutionContext` — see below — and is what gets marshalled into/out of `Workflow.State` at persist/rehydrate.

**Activity** ([`Activity`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/Activity.cs#L10-L159), [`IActivity`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/IActivity.cs#L9-L87)) — A node in the workflow graph. Two kinds:
- **Event activity** ([`EventActivity : Activity, IEvent`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/EventActivity.cs#L5-L12)) — Entry points or resumption points. Base `Execute` returns `Halt()`; the `ResumeAsync` override does the real work when the matching event arrives.
- **Task activity** ([`TaskActivity`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/TaskActivity.cs#L5-L9), `TaskActivity<T>`) — Work steps that produce outcomes which drive transitions.

**Outcome** ([`Outcome`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/Outcome.cs#L7-L23)) — A named exit point on an activity (`"Done"`, `"True"`/`"False"`, `"Success"`/`"Failure"`, etc.). Activity returns one or more outcome names as part of `ActivityExecutionResult`; transitions key off them.

**Transition** — An edge in the graph: `SourceActivityId` + `SourceOutcomeName` → `DestinationActivityId`.

**Blocking activity** ([`BlockingActivity`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/BlockingActivity.cs#L3-L18)) — An event-activity that a halted workflow is waiting on. Has `ActivityId`, `Name`, `IsStart`. Removed from the instance when the matching event arrives and execution resumes.

**Workflow execution context** ([`WorkflowExecutionContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/WorkflowExecutionContext.cs#L3-L146)) — The live state of a running workflow: input, output, properties, per-activity `ActivityContext`, cancellation token, `LastResult`, `ExecutedActivities`.

**Workflow status** ([`WorkflowStatus`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/WorkflowStatus.cs#L5-L15) enum) — `Idle`, `Starting`, `Resuming`, `Executing`, `Halted`, `Finished`, `Faulted`, `Aborted`.

**Activity execution result** ([`ActivityExecutionResult`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/ActivityExecutionResult.cs#L3-L22)) — `Outcomes : IEnumerable<string>` + `IsHalted : bool`. Static `Empty` and `Halted` presets.

**Correlation id** — An opaque string attached to a workflow instance; used when resuming to match an event to the right instance (e.g. a content item id so `ContentPublishedEvent` resumes only the workflow waiting on *that* item).

**Workflow manager** ([`IWorkflowManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Services/IWorkflowManager.cs#L8-L69), [`WorkflowManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L15-L601)) — The orchestrator. `TriggerEventAsync` fans out to start new instances + resume halted ones. See [Workflow Execution Flow](repositories/OrchardCore/flows/workflow-execution.md).

---

## Templating & Rendering

**Liquid** — The primary templating language in OC. Implemented via the Fluid library. Used for shape templates (`.liquid`), content templates, workflow expressions. See [Liquid](repositories/OrchardCore/concepts/Liquid.md).

**Razor** — `.cshtml` templates: the other shape-template option. Runs through the MVC Razor view engine with OC's `RazorPage` base class that adds `DisplayAsync` helper.

**Liquid filter** ([`ILiquidFilter`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Liquid.Abstractions/ILiquidFilter.cs#L6-L9)) — A Fluid filter registered into OC's Liquid runtime (e.g. `ShapeRenderFilter`, `BuildDisplayFilter`).

**Liquid tag** — A Fluid tag that extends the language (e.g. `ShapeTag`, `ShapeDisplayTypeTag`).

**Shape template view engine** ([`IShapeTemplateViewEngine`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/ShapeTemplateStrategy/IShapeTemplateViewEngine.cs#L6-L10)) — The pluggable renderer for template files. [`RazorShapeTemplateViewEngine`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Razor/RazorShapeTemplateViewEngine.cs#L17-L152) handles `.cshtml`; a Liquid equivalent handles `.liquid`.

**Tag helper** — ASP.NET Core tag helpers, with OC variants like [`BaseShapeTagHelper`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/TagHelpers/BaseShapeTagHelper.cs#L6-L180) that render shapes from Razor.

---

## Events & Handlers — the pattern

OC uses a pervasive "handler chain with paired before/after events" pattern. Every meaningful operation is wrapped in `Xxxing` (forward) and `Xxxed` (reversed) handler invocations.

**Content handler** ([`IContentHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Handlers/IContentHandler.cs#L3-L62)) — Fires on content lifecycle. Paired `Xxxing`/`Xxxed` events: `Activating/Activated`, `Initializing/Initialized`, `Creating/Created`, `Loading/Loaded`, `Importing/Imported`, `Updating/Updated`, `Validating/Validated`, `Restoring/Restored`, `Versioning/Versioned`, `DraftSaving/DraftSaved`, `Publishing/Published`, `Unpublishing/Unpublished`, `Removing/Removed`, `Cloning/Cloned`. Plus one unpaired hook: `GetContentItemAspectAsync` (aspect collection, not a lifecycle event). See [Content Save Flow](repositories/OrchardCore/flows/content-save.md).

**Part handler** ([`IContentPartHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Handlers/IContentPartHandler.cs#L6-L35)) — Same shape, scoped to a specific part type.

**Field handler** ([`IContentFieldHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Handlers/IContentFieldHandler.cs#L6-L35)) — Same shape, scoped to a specific field type.

**Display handler** ([`IContentDisplayHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/IContentDisplayHandler.cs#L9-L14)) — Shape construction during `BuildDisplayAsync`. [`ContentItemDisplayCoordinator`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/ContentItemDisplayCoordinator.cs#L17-L388) is the single shipped implementation, which drives drivers.

**Shape display events** ([`IShapeDisplayEvents`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Implementation/IShapeDisplayEvents.cs#L3-L11)) — Global hooks during shape rendering: `DisplayingAsync`, `DisplayedAsync`, `DisplayingFinalizedAsync` (always fires, even on error).

**Modular tenant events** (`IModularTenantEvents`) — Shell lifecycle (see Tenancy).

**Recipe event handler** ([`IRecipeEventHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Recipes.Abstractions/Events/IRecipeEventHandler.cs#L10-L17)) — Recipe start/step/complete hooks.

**Pattern roles**:
- **Handler** — responds to an event. Many per interface.
- **Coordinator** — a handler that dispatches to many sub-handlers (`ContentItemDisplayCoordinator`, [`ContentPartHandlerCoordinator`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/Handlers/ContentPartHandlerCoordinator.cs#L10-L542)). Singleton role with fan-out responsibility.
- **Resolver** — picks one result from many candidates ([`IShapeBindingResolver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/IShapeBindingResolver.cs#L10-L13), [`IPlacementInfoResolver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/IPlacementInfoResolver.cs#L6-L14), [`IContentPartDisplayDriverResolver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/IContentPartDisplayDriverResolver.cs#L3-L7)). Resolution strategy, not event handling.
- **Factory** — builds something stateful ([`IShellContextFactory`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Builders/IShellContextFactory.cs#L9-L27), `IShellContainerFactory`).
- **Manager** — stateful orchestrator (`IDataMigrationManager`, `IWorkflowManager`, [`IContentManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/IContentManager.cs#L8-L158), [`IContentItemDisplayManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/IContentItemDisplayManager.cs#L10-L15)).
- **Store** — YesSql-backed document storage facade ([`IWorkflowStore`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Services/IWorkflowStore.cs#L5-L20), [`IContentDefinitionStore`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/IContentDefinitionStore.cs#L5-L21), [`IShellDescriptorManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Descriptor/IShellDescriptorManager.cs#L8-L23)).

---

## Security & Permissions

**Permission** — A named authorisation unit. Modules declare permissions; roles aggregate them; `IAuthorizationService.AuthorizeAsync` checks them. See [Permission](repositories/OrchardCore/concepts/Permission.md).

**Role** — A named collection of permissions assigned to users.

**User** — The authenticated identity: email, password, profile, roles.

**Claim** — ASP.NET Core `Claim` used in auth. OC can translate permissions to claims via authorisation handlers.

---

## Naming conventions

OC follows a strict project-naming convention that encodes where code lives:

**X.Abstractions** — Contracts: interfaces, models, constants. No runtime logic. Referenced by both consumers and implementers.

**X** or **X.Core** — The main runtime implementation of X. Depends on `X.Abstractions`.

**X.Display** — Display driver integration for X (drivers, shapes, views).

**X.GraphQL** — GraphQL query/mutation definitions for X's models.

**X.Liquid** — Liquid filters/tags that expose X to templates.

**X.FileSystem / X.AmazonS3 / X.AzureBlob / X.Sqlite / etc.** — Swappable backends of a service X.

**Pattern suffixes** (naming the role of a class):
- `-Manager` — stateful orchestrator
- `-Store` — document storage facade
- `-Factory` — builder of stateful things
- `-Handler` — event responder
- `-Coordinator` — fan-out handler
- `-Resolver` — candidate picker
- `-Provider` — supplies data/config to the framework
- `-Driver` — contributes shapes during display
- `-Descriptor` — metadata record
- `-Context` — state container passed between stages

---

## Context-dependent terms

Terms that mean different things in different OC contexts:

**"Session"** — In YesSql: `ISession`, unit of work. In ASP.NET: HTTP session (rarely used in OC). In Workflows: loosely "one execution run". *If unclarified, assume YesSql.*

**"Index"** — In YesSql: a projection of documents (e.g. `ContentItemIndex`). In Search modules (Lucene/AzureAI/Elasticsearch): an external search index managed via `IDocumentIndexManager`. In SQL sense: a B-tree index on a column. *These are three distinct things*; OC maintains both YesSql indexes (at every commit) and external search indexes (via deferred tasks after commit).

**"Container"** — In OC shell context: the tenant's `IServiceProvider`. In `.NET DI`: `IServiceProvider`. In Docker: unrelated. *Always the tenant container.*

**"Zone"** — In OC display: a named slot in a layout/shape. In DNS/AWS: unrelated. *Display slot.*

**"Scope"** — In OC: `ShellScope`, the per-request wrapper. In DI: scoped service lifetime, which is tied to `ShellScope`. *OC's `ShellScope` is the thing that materialises "scoped" lifetime for tenant services.*

**"Driver"** — In OC display: `IDisplayDriver` and variants. In .NET: a device/data driver. *Display driver unless qualified.*

**"Document"** — In YesSql: a stored JSON object. In HTML/Word/etc.: a file. *JSON-in-YesSql.*

**"Site"** — In OC: the per-tenant settings document (title, culture, theme). Confusingly, "Site" is also used for "tenant" in some admin UI copy. *A tenant has one Site settings document.*

---

## Heritage terms

OC inherited much of its model from Orchard 1.x. Terms where 1.x usage differs or where transitions are still in flight:

- **Content record** → now **YesSql document + indexes**. Old ORM-record model replaced by document-with-projections.
- **Dynamic content** → **ContentItem**. Same concept, new name.
- **Content handlers** — the interface name survived. Pattern is identical.
- **Parts and fields** — survived with near-identical semantics.
- **OrchardDoc** — the Orchard 1.x documentation repository, indexed here as transitive context.
- **Tokens** — 1.x had a Tokens module for substitution. In OC, Liquid largely replaces it (though a Tokens module still exists for some scenarios).

---

*When a term doesn't appear here, first check `repositories/OrchardCore/concepts/` for a capsule, then check the source via RepoQL. Terminology that's obvious from common English or standard .NET doesn't need translation.*
