---
description: A reusable behaviour-plus-data bundle that composes onto content types
tags: [concept, orchardcore, content, contentpart, composition]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# ContentPart

### Capsule: ContentPart

**Invariant**
A content part is a named, reusable bundle of data and behaviour that composes onto one or more content types.

**Example**
[`TitlePart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Title/Models/TitlePart.cs#L5) adds a `Title` string and the driver logic to display and edit it. Any type that composes `TitlePart` gets this capability without inheritance. `BlogPost`, `Page`, and `Article` all compose `TitlePart` independently; a change to `TitlePart` affects all three.
//BOUNDARY: A part belongs to the type by composition, not inheritance; enabling or disabling a part on one type does not affect its use on another type.

**Depth**
- A [`ContentPart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/ContentPart.cs#L3) C# class holds strongly typed data; its behaviour comes from registered drivers (display, edit, migration, index)
- [`ContentPartDefinition`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Metadata/Models/ContentPartDefinition.cs#L5) is the metadata; [`ContentTypePartDefinition`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Metadata/Models/ContentTypePartDefinition.cs#L5) is the binding of that part into a specific type
- Parts can carry fields — named data slots configured at the type level (see `ContentField`)
- Module features can contribute parts that any tenant can compose onto its types
- Distinction: a part is reusable across types; a field is a reusable data element within a part binding
- SeeAlso: ContentItem, ContentType, ContentField, DisplayDriver
