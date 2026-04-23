---
description: The named shape of a content item — a composition of parts, configured per tenant and stored as metadata
tags: [concept, orchardcore, content, contenttype, composition]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# ContentType

### Capsule: ContentType

**Invariant**
A content type is a named composition of content parts plus per-tenant settings, defined as metadata rather than a C# class.

**Example**
A tenant defines a `BlogPost` type by composing [`TitlePart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Title/Models/TitlePart.cs#L5), [`AutoroutePart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Autoroute.Core/Model/AutoroutePart.cs#L5), [`HtmlBodyPart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Html/Models/HtmlBodyPart.cs#L5), and [`ListPart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Lists/Models/ListPart.cs#L5). The [`ContentTypeDefinition`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Metadata/Models/ContentTypeDefinition.cs#L6) stores the part list, each part's settings (e.g. "allow anonymous preview"), and type-level settings (e.g. "Draftable", "Versionable"). New instances of `BlogPost` are content items whose payload matches this composition.
//BOUNDARY: Types are tenant-scoped; two tenants may have different `BlogPost` definitions with different parts.

**Depth**
- `ContentTypeDefinition` (extends [`ContentDefinition`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Metadata/Models/ContentDefinition.cs#L5)): declares `DisplayName` and `Parts: IEnumerable<ContentTypePartDefinition>`; inherits `Name` and `Settings: JsonObject` from the base
- [`ContentTypePartDefinition`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Metadata/Models/ContentTypePartDefinition.cs#L5) — binds a [`ContentPartDefinition`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Metadata/Models/ContentPartDefinition.cs#L5) into a type with part-specific settings for that binding
- Stored and managed via [`IContentDefinitionManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/IContentDefinitionManager.cs#L10); materialized at runtime by [`IContentManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/IContentManager.cs#L8)
- Recipes create types declaratively at tenant setup
- Distinction: the type is metadata; the `ContentItem` is the instance; the part is a reusable behaviour+data bundle
- SeeAlso: ContentItem, ContentPart, ContentField, Recipe
