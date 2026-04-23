---
description: The toggleable unit of capability that a tenant enables or disables
tags: [concept, orchardcore, feature, toggle, dependency]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Feature

### Capsule: Feature

**Invariant**
A feature is the toggleable unit a tenant enables; it has an id, dependencies, and contributes services only when enabled for that tenant.

**Example**
`OrchardCore.Users.ChangeEmail` is a feature inside the `OrchardCore.Users` module. When a tenant enables it, its startup class (marked `[Feature("OrchardCore.Users.ChangeEmail")]`) contributes DI registrations, permissions, and admin menu entries. Disable it and those contributions go away at the next shell rebuild.
//BOUNDARY: Disabling a feature rebuilds the shell; services registered by that feature are gone, but data it wrote is not removed unless the feature provides a cleanup migration.

**Depth**
- [`IFeatureInfo`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Extensions/Features/IFeatureInfo.cs#L3): `Id`, `Name`, `Priority`, `Category`, `Description`, `Extension`, `Dependencies`, `DefaultTenantOnly`, `IsAlwaysEnabled`, `EnabledByDependencyOnly`
- A module with no `[Feature]` attributes declares exactly one feature (the implicit module-named feature)
- `Dependencies` means another feature must be enabled first; the framework computes the transitive set
- `IsAlwaysEnabled` forces the feature on; `EnabledByDependencyOnly` hides it from the admin UI as an independent toggle
- `DefaultTenantOnly` restricts the feature to the root tenant (e.g. tenant-administration features)
- SeeAlso: Module, Tenant, Permission
