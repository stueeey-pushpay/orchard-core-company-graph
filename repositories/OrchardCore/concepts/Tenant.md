---
description: The isolated per-site container that owns its own feature set, configuration, and dependency-injection scope
tags: [concept, orchardcore, tenant, shell, multi-tenancy]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Tenant

### Capsule: Tenant

**Invariant**
A tenant is an isolated per-site shell with its own enabled-feature set, configuration, and DI container, routed from the incoming request.

**Example**
A single OrchardCore process hosts `default`, `marketing`, and `support` tenants. Each gets its own [`ShellSettings`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/ShellSettings.cs#L14), its own [`ShellDescriptor`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Descriptor/Models/ShellDescriptor.cs#L8) listing enabled features, its own [`ShellContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Builders/ShellContext.cs#L9) with a distinct service provider, and its own layered configuration at `App_Data/Sites/{tenant}/appsettings.json`.
//BOUNDARY: Tenants share the host process and the module catalogue on disk; they do not share runtime state or DI scope.

**Depth**
- `ShellSettings` — per-tenant name, state, and layered configuration
- `ShellDescriptor` — the list of features enabled for this tenant
- `ShellContext` — the live container plus its service provider, rebuilt when feature set changes
- [`ShellHost`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Shell/ShellHost.cs#L16) — the registry of active tenants; routes requests to the right `ShellContext`
- [`TenantState`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Models/TenantState.cs#L6) — lifecycle (`Uninitialized` → `Initializing` → `Running`; plus `Disabled` and `Invalid`)
- SeeAlso: Module, Feature, Recipe
