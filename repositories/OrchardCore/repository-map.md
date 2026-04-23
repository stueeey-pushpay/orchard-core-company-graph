---
description: Annotated folder tree of the OrchardCore repository — what lives where, and the conventions that make it legible
tags: [repository-map, orchardcore, framework, cms, modules, conventions]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# OrchardCore — repository map

[`github://orchardcms/OrchardCore`](https://github.com/OrchardCMS/OrchardCore) holds two products in one tree: a modular, multi-tenant ASP.NET Core framework, and a CMS composed of modules on top of that framework. Stewarded by the .NET Foundation, BSD-3-Clause. Contributor conventions, commands, and extension-point walkthroughs live in [`AGENTS.md`](https://github.com/OrchardCMS/OrchardCore/blob/main/AGENTS.md); project description and links in [`README.md`](https://github.com/OrchardCMS/OrchardCore/blob/main/README.md).

## Conventions

Three invariants make the tree legible. Read them first.

### Capsule: FrameworkPlusCms

**Invariant**
The framework and the CMS share one repo; the CMS is composed of modules like any other consumer.

**Example**
Two web hosts make the split explicit: [`src/OrchardCore.Mvc.Web`](https://github.com/OrchardCMS/OrchardCore/tree/main/src/OrchardCore.Mvc.Web) uses the framework without the CMS; [`src/OrchardCore.Cms.Web`](https://github.com/OrchardCMS/OrchardCore/tree/main/src/OrchardCore.Cms.Web) composes the full CMS — modules and themes — through MSBuild target imports.
//BOUNDARY: The framework can be used without the CMS. The CMS cannot be used without the framework.

**Depth**
- Modules in [`src/OrchardCore.Modules`](https://github.com/OrchardCMS/OrchardCore/tree/main/src/OrchardCore.Modules) are not privileged; a third party composes its own site the same way
- The CMS is a curated selection of modules plus themes plus wiring, not a distinct product

---

### Capsule: AbstractionsBesideImplementation

**Invariant**
Each subsystem splits into a contracts project and a runtime project, named by suffix.

**Example**
Content management appears as four projects: `ContentManagement.Abstractions` (interfaces, records), `ContentManagement` (runtime), `ContentManagement.Display` (display-driver integration), `ContentManagement.GraphQL` (GraphQL bindings).
//BOUNDARY: Not every subsystem uses every variant; simple ones may only have `Abstractions` + runtime.

**Depth**
- `X.Abstractions` — contracts modules implement; stable and small
- `X` — runtime implementation
- `X.Core` — shared implementation between backends (e.g. `Lucene.Core`, `Indexing.Core`)
- `X.Display`, `X.GraphQL`, `X.Liquid`, `X.TagHelpers` — integration suffixes
- `X.FileSystem`, `X.AmazonS3`, `X.AzureBlob` — backend-per-provider suffixes

---

### Capsule: ModuleSkeleton

**Invariant**
A module declares itself via a standard set of files at its root; behaviour comes from implementing framework contracts.

**Example**
[`src/OrchardCore.Modules/OrchardCore.Contents/`](https://github.com/OrchardCMS/OrchardCore/tree/main/src/OrchardCore.Modules/OrchardCore.Contents) contains [`Manifest.cs`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/Manifest.cs), [`Startup.cs`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/Startup.cs), [`Migrations.cs`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/Migrations.cs), [`Permissions.cs`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/Permissions.cs), [`AdminMenu.cs`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/AdminMenu.cs), [`Shapes.cs`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/Shapes.cs), [`placement.json`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/placement.json), [`Assets.json`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/Assets.json), and the [`.csproj`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/OrchardCore.Contents.csproj).
//BOUNDARY: Simpler modules may omit shapes, admin menus, or migrations.

**Depth**
- Any module can be enabled or disabled per tenant; the skeleton declares what the module contributes when active
- Community modules (e.g. `OrchardCoreContrib.Modules`) follow the same skeleton
- Reading `Manifest.cs` then `Startup.cs` tells you what a module does and how it joins the system

---

## The tree

```
OrchardCore/
├── AGENTS.md                            Contributor + agent guidelines. Conventions, commands, extension points. Read first.
├── README.md                            Project summary, docs link, support channels.
├── CONTRIBUTING.md                      Contribution workflow.
├── SECURITY.md                          Vulnerability reporting.
├── CODE-OF-CONDUCT.md                   Community conduct.
├── LICENSE                              BSD-3-Clause.
├── OrchardCore.slnx                     The solution (XML-format sln).
├── Directory.Build.props                MSBuild config applied to every project.
├── Directory.Packages.props             Central package-version management.
├── global.json                          .NET SDK pin.
├── mkdocs.yml                           Doc-site build (src/docs → docs.orchardcore.net).
├── package.json, yarn.lock              Frontend tooling at the repo level.
├── build.config.mjs                     Frontend build orchestration.
├── eslint.config.mjs, .prettierrc       Frontend lint + format.
├── Dockerfile, Dockerfile-CI            Container builds (release + CI variants).
├── cleanup.sh, cleanup.bat              Local working-copy cleanup helpers.
│
├── .github/
│   ├── workflows/                       CI for PRs, preview builds, and stable releases.
│   └── ISSUE_TEMPLATE/                  GitHub issue templates.
│
├── .scripts/
│   ├── assets-manager/                  Per-module asset pipeline; reads each module's Assets.json.
│   └── bloom/                           Shared JavaScript framework for Orchard Core's admin UI (components, localizations, utilities).
│
├── .agents/skills/                      Agent skills used by the project itself (markdown definitions).
│
├── src/                                 The product.
│   │
│   ├── OrchardCore/                     The framework. Projects organised by subsystem, named per AbstractionsBesideImplementation.
│   │                                    Major subsystems present:
│   │                                      core host        — OrchardCore, Abstractions, Infrastructure{.Abstractions,}, Mvc.Core
│   │                                      content          — ContentManagement{.Abstractions,,.Display,.GraphQL}, ContentFields.Core, ContentTypes.Abstractions, Contents.Core, Contents.TagHelpers, ContentLocalization.Abstractions, ContentPreview.Abstractions
│   │                                      display          — DisplayManagement{.Abstractions,,.Liquid}
│   │                                      admin + nav      — Admin.Abstractions, AdminMenu.Abstractions, Navigation.Core
│   │                                      users            — Users.{Abstractions,Core}, Roles.{Abstractions,Core}
│   │                                      data             — Data{.Abstractions,}, Data.YesSql{.Abstractions,}  (YesSql document DB is the default)
│   │                                      file storage     — FileStorage.{Abstractions,FileSystem,AmazonS3,AzureBlob}
│   │                                      indexing         — Indexing.{Abstractions,Core}
│   │                                      search backends  — Lucene.Core, Elasticsearch.Core, AzureAI.Core, Search.{Abstractions,Elasticsearch.Abstractions,Lucene.Abstractions}
│   │                                      recipes + setup  — Recipes.{Abstractions,Core}, Setup.{Abstractions,Core}, Settings.Core, Features.Core
│   │                                      media            — Media.{Abstractions,Core}
│   │                                      workflows        — Workflows.Abstractions, Rules.{Abstractions,Core}, Flows.Core
│   │                                      email + sms      — Email.{Abstractions,Core}, Sms.{Abstractions,Core}
│   │                                      localization     — Localization.{Abstractions,Core}
│   │                                      resources        — ResourceManagement{,.Abstractions,.Core}
│   │                                      scripting        — Scripting.JavaScript, Liquid.Abstractions, Markdown.Abstractions
│   │                                      feeds + sitemaps — Feeds.{Abstractions,Core}, Sitemaps.Abstractions
│   │                                      APIs             — Apis.GraphQL.{Abstractions,Client}, MetaWeblog.Abstractions, XmlRpc.Abstractions
│   │                                      auth + captcha   — OpenId.Core, ReCaptcha.Core
│   │                                      notifications    — Notifications.{Abstractions,Core}
│   │                                      audit trail      — AuditTrail.Abstractions
│   │                                      queries          — Queries.{Abstractions,Core}
│   │                                      url rewriting    — UrlRewriting.{Abstractions,Core}
│   │                                      deployment       — Deployment.{Abstractions,Core}
│   │                                      taxonomies       — Taxonomies.Core
│   │                                      autoroute        — Autoroute.Core
│   │                                      shortcodes       — Shortcodes.Abstractions
│   │                                      seo              — Seo.Abstractions
│   │                                      health checks    — HealthChecks.Abstractions
│   │                                      dynamic cache    — DynamicCache.Abstractions
│   │                                      redis            — Redis.Abstractions
│   │                                      logging sinks    — Logging.NLog, Logging.Serilog
│   │                                      tenancy hosting  — Shells.Azure
│   │                                      configuration    — Configuration.KeyVault
│   │                                    MSBuild-only projects (consumed by apps via imports, not runtime code):
│   │                                      Application.Targets, Application.Mvc.Targets, Application.Cms.Core.Targets, Application.Cms.Targets, Module.Targets, Theme.Targets
│   │                                    Source generators:
│   │                                      SourceGenerators
│   │
│   ├── OrchardCore.Modules/             Composable features, each follows ModuleSkeleton. Categories:
│   │                                      content model       — Contents, ContentFields, ContentTypes, ContentLocalization, ContentPreview, Alias, Autoroute, Title
│   │                                      admin UI            — Admin, AdminDashboard, AdminMenu, Diagnostics, HealthChecks, MiniProfiler
│   │                                      identity + security — Users, Roles, Security, ReCaptcha
│   │                                      external auth       — Facebook, GitHub, Google, Twitter, Microsoft.Authentication, OpenId
│   │                                      display + layout    — Themes, Layers, Widgets, Menu, Navigation, Templates, Placements, Resources, Liquid, Markdown, Html, Shortcodes, Scripting
│   │                                      content composition — Lists, Flows, Forms, Taxonomies, Settings, CustomSettings
│   │                                      media               — Media, Media.AmazonS3, Media.Azure, Media.Indexing.OpenXML, Media.Indexing.Pdf
│   │                                      search + queries    — Search, Lucene, Elasticsearch, AzureAI, Queries, Indexing
│   │                                      workflows + rules   — Workflows, Rules, BackgroundTasks
│   │                                      recipes + lifecycle — Recipes, Setup, AutoSetup, Deployment, Deployment.Remote, PublishLater, ArchiveLater, Features
│   │                                      tenancy + infra     — Tenants, DataLocalization, DataProtection.Azure, DynamicCache, Redis, ResponseCompression, Https, Cors, ReverseProxy, HomeRoute, UrlRewriting
│   │                                      comms               — Email, Email.Smtp, Email.Azure, Sms, Sms.Azure, Notifications
│   │                                      ops + audit         — AuditTrail
│   │                                      APIs                — Apis.GraphQL, Feeds, XmlRpc
│   │                                      seo + discovery     — Seo, Sitemaps
│   │                                      localization        — Localization
│   │                                      geo                 — Spatial
│   │                                      samples             — Demo, Mvc.HelloWorld
│   │
│   ├── OrchardCore.Themes/              Themes that ship in the repo.
│   │   ├── TheAdmin                     Admin UI theme.
│   │   ├── TheTheme                     Default CMS theme.
│   │   ├── TheBlogTheme                 Seed theme for blogs.
│   │   ├── TheAgencyTheme               Seed theme for agency/marketing sites.
│   │   ├── TheComingSoonTheme           Seed theme for pre-launch pages.
│   │   └── SafeMode                     Fallback theme for setup failures and render-time breakage.
│   │
│   ├── OrchardCore.Cms.Web/             Web host composing the full CMS. Small — wiring, not features.
│   ├── OrchardCore.Mvc.Web/             Web host using the framework without the CMS. Smallest example of framework-only usage.
│   │
│   ├── OrchardCore.Build/               Shared MSBuild helpers.
│   ├── Templates/                       `dotnet new` templates for Orchard Core projects.
│   └── docs/                            Documentation site source. mkdocs builds it into docs.orchardcore.net.
│
└── test/
    ├── OrchardCore.Tests                Primary unit-test suite.
    ├── OrchardCore.Tests.Integration    Integration tests spanning multiple framework pieces.
    ├── OrchardCore.Tests.Modules        Tests scoped to specific modules.
    ├── OrchardCore.Tests.Features       Feature-toggle and enablement tests.
    ├── OrchardCore.Tests.Pages          Admin-Pages rendering tests.
    ├── OrchardCore.Tests.Themes         Theme rendering tests.
    ├── OrchardCore.Tests.Functional     End-to-end / Playwright browser tests.
    ├── OrchardCore.Abstractions.Tests   Contract-level tests for abstractions projects.
    └── OrchardCore.Benchmarks           Performance benchmarks (BenchmarkDotNet).
```

## Where to look first

| Need | Start at |
|------|----------|
| The contract for a subsystem | [`src/OrchardCore/`](https://github.com/OrchardCMS/OrchardCore/tree/main/src/OrchardCore)`<Subsystem>.Abstractions` |
| How a module plugs in | Any [`src/OrchardCore.Modules/`](https://github.com/OrchardCMS/OrchardCore/tree/main/src/OrchardCore.Modules)`<Module>/` — read `Manifest.cs` then `Startup.cs` |
| Smallest CMS composition | [`src/OrchardCore.Cms.Web`](https://github.com/OrchardCMS/OrchardCore/tree/main/src/OrchardCore.Cms.Web) |
| Smallest framework-only composition | [`src/OrchardCore.Mvc.Web`](https://github.com/OrchardCMS/OrchardCore/tree/main/src/OrchardCore.Mvc.Web) |
| Contributor conventions + commands | [`AGENTS.md`](https://github.com/OrchardCMS/OrchardCore/blob/main/AGENTS.md) |
| Published docs | [docs.orchardcore.net](https://docs.orchardcore.net/) — source in [`src/docs`](https://github.com/OrchardCMS/OrchardCore/tree/main/src/docs) |
