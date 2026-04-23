---
description: A named, typed data element attached to a content part within a content type
tags: [concept, orchardcore, content, contentfield, composition]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# ContentField

### Capsule: ContentField

**Invariant**
A content field is a named, typed data element attached to a content part binding within a content type.

**Example**
A tenant adds a [`TextField`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentFields.Core/Fields/TextField.cs#L5) called `Subtitle` to the [`TitlePart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Title/Models/TitlePart.cs#L5) binding of its `BlogPost` type. The [`ContentPartFieldDefinition`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Metadata/Models/ContentPartFieldDefinition.cs#L5) records the field's name, its field type (`TextField`), and per-field settings (placeholder, max length). Each `BlogPost` content item then carries a `Subtitle` value inside its `TitlePart` payload.
//BOUNDARY: Fields are attached to part bindings, not to the part definition itself; the same part used on two types can have different fields on each.

**Depth**
- `ContentPartFieldDefinition`: `Name`, `FieldDefinition` (the field type), `Settings`
- Field types (`TextField`, [`NumericField`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentFields.Core/Fields/NumericField.cs#L5), [`BooleanField`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentFields.Core/Fields/BooleanField.cs#L5), [`ContentPickerField`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentFields.Core/Fields/ContentPickerField.cs#L5), [`DateField`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentFields.Core/Fields/DateField.cs#L5), …) are contributed by `OrchardCore.ContentFields`; [`MediaField`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Media.Core/Fields/MediaField.cs#L5) is contributed by `OrchardCore.Media`
- A field has its own drivers (display, edit) — rendering and editing are per-field-type
- Distinction: a part is a reusable behaviour bundle; a field is a single typed value slot inside a part binding on a specific type
- SeeAlso: ContentPart, ContentType, DisplayDriver
