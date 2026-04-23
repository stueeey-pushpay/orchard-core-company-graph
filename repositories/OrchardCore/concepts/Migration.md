---
description: The per-feature schema-evolution class whose Create and UpdateFromN methods run sequentially to bring a tenant's data up to date
tags: [concept, orchardcore, migration, schema, yessql]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Migration

### Capsule: Migration

**Invariant**
A migration is a class with a `Create` or `CreateAsync` method and zero or more `UpdateFromN` or `UpdateFromNAsync` methods, discovered by reflection and run sequentially to evolve a feature's schema.

**Example**
[`OpenIdMigrations`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.OpenId.Core/YesSql/Migrations/OpenIdMigrations.cs#L9) : [`DataMigration`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql.Abstractions/DataMigration.cs#L23) ships `CreateAsync()` plus `UpdateFrom1Async()`…`UpdateFrom7Async()`. When a tenant enables the `OrchardCore.OpenId` feature, the migration manager records the latest version it has run; on next activation it runs only the update methods that have not yet been applied to that tenant. Sync variants (`Create()`, `UpdateFromN()`) are equally valid.
//BOUNDARY: Migrations cannot return to a previous state; they are forward-only. Disabling a feature does not undo its migrations.

**Depth**
- [`IDataMigration`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql.Abstractions/IDataMigration.cs#L9) — contract with a single `ISchemaBuilder` property
- `DataMigration` — abstract base class; subclasses live in each feature
- [`IDataMigrationManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.Abstractions/IDataMigrationManager.cs#L6) — orchestrates which migrations to run per tenant/feature
- [`DataMigrationRecord`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data/Migration/Records/DataMigrationRecord.cs#L6) — stores the applied version per feature, per tenant
- [`AutomaticDataMigrations`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data/Migration/AutomaticDataMigrations.cs#L11) — [`ModularTenantEvents`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/ModularTenantEvents.cs#L5)`.ActivatingAsync` hook that runs pending migrations at shell activation
- Convention: `Create`/`CreateAsync` returns a starting version; each `UpdateFromN`/`UpdateFromNAsync` returns the new version number
- SeeAlso: Recipe, Feature, YesSql
