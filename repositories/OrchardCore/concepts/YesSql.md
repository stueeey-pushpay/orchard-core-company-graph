---
description: The document-database abstraction over SQL that stores content items, settings, and indexes
tags: [concept, orchardcore, yessql, data, document-store]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# YesSql

### Capsule: YesSql

**Invariant**
YesSql stores application objects as JSON documents in a SQL database and projects queryable slices into index tables defined per feature.

**Example**
A [`ContentItem`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/ContentItem.cs#L8) is persisted as a single JSON document in a documents table. A feature that needs to query content items by `Published` + `ContentType` defines a [`ContentItemIndex`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/Records/ContentItemIndex.cs#L5) with those columns; YesSql projects the document into that index on save, and LINQ queries against the index return the full documents.
//BOUNDARY: Document updates are coarse — the whole JSON is rewritten each save. Indexes are rebuilt from documents; they are projections, not independent data.

**Depth**
- Documents — serialized objects; each has a type, id, and JSON payload
- Indexes — tables whose columns are projected from documents for querying; each index is a class defined with a mapping
- Sessions — unit of work (`ISession`) batching reads and writes across documents and indexes
- Per-tenant table naming — [`ITableNameConventionFactory`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql.Abstractions/ITableNameConventionFactory.cs#L5) builds an `ITableNameConvention` (YesSql interface) per tenant from [`DatabaseTableOptions`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.Abstractions/DatabaseTableOptions.cs#L3), so tenants sharing a database get distinct table prefixes
- Schema evolution — [`DataMigration`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql.Abstractions/DataMigration.cs#L23) classes use `ISchemaBuilder` to create and alter index tables
- Backends — SQLite, SQL Server, MySQL, PostgreSQL; selected per-tenant via configuration
- Distinction: a document is the stored object; an index is the queryable projection; a migration is the mechanism to create or alter index schemas
- SeeAlso: ContentItem, Migration
