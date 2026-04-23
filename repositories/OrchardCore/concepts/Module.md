---
description: A deployable package of features that ships code, configuration, and assets as one unit
tags: [concept, orchardcore, module, extension, manifest]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Module

### Capsule: Module

**Invariant**
A module is a deployable package that ships one or more features as code, configuration, and assets, declared by a [`ModuleAttribute`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/Manifest/ModuleAttribute.cs#L12) (or `Manifest.cs`).

**Example**
`src/OrchardCore.Modules/OrchardCore.Contents` ships the `OrchardCore.Contents` feature as its implicit module-named feature, carrying `Startup.cs`, `Migrations.cs`, `Permissions.cs`, `AdminMenu.cs`, `Shapes.cs`, `placement.json`, `Assets.json`, and a `.csproj` that imports `OrchardCore.Module.Targets`.
//BOUNDARY: The module is the delivery unit; enabling or disabling happens at feature granularity, not module granularity.

**Depth**
- `ModuleAttribute` extends [`FeatureAttribute`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/Manifest/FeatureAttribute.cs#L16): the module implicitly declares one feature named after itself
- Additional features within a module are declared with `[Feature]` attributes on types or in `Manifest.cs`
- Distinction: a module is physical packaging; a feature is the toggleable capability the module provides
- SeeAlso: Feature, ModuleSkeleton (in repository map)
