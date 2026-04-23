---
description: The dynamic view-model object that the display system renders through named templates
tags: [concept, orchardcore, shape, display, rendering]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Shape

### Capsule: Shape

**Invariant**
A shape is a dynamic, composable view-model object carrying metadata that determines which template renders it.

**Example**
A content item's display returns a `Content` shape composed of [`TitlePart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Title/Models/TitlePart.cs#L5), [`HtmlBodyPart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Html/Models/HtmlBodyPart.cs#L5), and [`ListPart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Lists/Models/ListPart.cs#L5) child shapes. Each carries [`ShapeMetadata`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Shapes/ShapeMetadata.cs#L9) (`Type`, `DisplayType`, `Alternates`, `Wrappers`). The rendering pipeline selects a template by matching that metadata against the tenant's shape table.
//BOUNDARY: Shapes are not classes; properties can be added dynamically. Strong typing comes from the shape's `Type` name, not its C# type.

**Depth**
- [`Shape`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Shapes/Shape.cs#L9) : [`Composite`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Shapes/Composite.cs#L6), [`IShape`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/IShape.cs#L13), [`IPositioned`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/IPositioned.cs#L3), `IEnumerable<object>` — holds `Id`, `TagName`, `Classes`, `Attributes`, `Items`, `Metadata`
- `ShapeMetadata` — `Type`, `DisplayType`, `Alternates`, `Wrappers`, `Differentiator`, `Prefix`, positioning (`Position`, `Tab`, `Card`, `Column`)
- Templates resolve by name from the shape table ([`ShapeTable`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/ShapeTable.cs#L3)): module/theme `.cshtml` or `.liquid` files
- Alternates are richer, more specific shape names that get priority when their template exists
- Distinction: a shape describes render intent; a placement rule decides location; a template produces markup
- SeeAlso: DisplayDriver, Placement, Theme
