---
description: The addressable, versioned content record — a content-typed JSON document with identity across versions
tags: [concept, orchardcore, content, contentitem, versioning]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# ContentItem

### Capsule: ContentItem

**Invariant**
A content item is a versioned record identified by a stable logical id plus a per-version id, carrying its type name and the JSON payload for its parts.

**Example**
A `BlogPost` content item has a `ContentItemId` that stays constant across drafts, publishes, and edits, and a `ContentItemVersionId` for each version. The payload stores the [`TitlePart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Title/Models/TitlePart.cs#L5) values, the [`AutoroutePart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Autoroute.Core/Model/AutoroutePart.cs#L5) alias, the body [`HtmlBodyPart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Html/Models/HtmlBodyPart.cs#L5), and any custom parts the type composes.
//BOUNDARY: Content items are polymorphic by `ContentType`; the shape of the JSON payload is determined by the [`ContentTypeDefinition`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Metadata/Models/ContentTypeDefinition.cs#L6), not by a C# class.

**Depth**
- `ContentItemId` — logical identity across all versions
- `ContentItemVersionId` — identity of a specific version
- `Published`, `Latest` — booleans; the item has at most one published and one latest version
- `Owner`, `Author`, `CreatedUtc`, `ModifiedUtc`, `PublishedUtc` — authorship and timestamps
- `DisplayText` — the item's text representation (shown in listings, logs, admin UI)
- `ContentType` — the name of the `ContentTypeDefinition` this item conforms to
- SeeAlso: ContentType, ContentPart, ContentField
