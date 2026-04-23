---
description: The rule system that decides where and how a shape renders on the page
tags: [concept, orchardcore, placement, shape, zone]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Placement

### Capsule: Placement

**Invariant**
Placement rules map a shape — given its type, display type, differentiator, and context — to a zone, position, alternates, and wrappers.

**Example**
A module ships `placement.json` that says: when [`TitlePart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Title/Models/TitlePart.cs#L5) renders on a `BlogPost` for `DisplayType=Summary`, place the shape in the `Header` zone at position `1`, add an `Alternate` named `TitlePart_Summary__BlogPost`, and wrap it in a `header` wrapper. The display pipeline applies those instructions without the driver knowing anything about zones.
//BOUNDARY: Placement is data, not code. It cannot produce shapes; it only positions shapes the drivers already produced.

**Depth**
- [`PlacementNode`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/ShapePlacementStrategy/PlacementFile.cs#L7) (the `placement.json` row): `Location`, `DisplayType`, `Differentiator`, `Alternates`, `Wrappers`, `ShapeType`, `Filters` — the match criteria plus the instructions to apply
- [`PlacementInfo`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/PlacementInfo.cs#L6) (the resolved result): `Location`, `ShapeType`, `Alternates`, `Wrappers`, `DefaultPosition`, `Zones`, positioning (`Position`, `Group`, `Tab`, `Card`, `Column`)
- [`ShapePlacementParsingStrategy`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/ShapePlacementStrategy/ShapePlacementParsingStrategy.cs#L12) (in `ShapePlacementStrategy` folder) loads `placement.json` into shape-table entries
- [`IPlacementInfoResolver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/IPlacementInfoResolver.cs#L6) resolves `PlacementInfo` for a given [`ShapePlacementContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/ShapeAlterationBuilder.cs#L200) (shape + display type + content type + display element)
- `Filters` narrow a `PlacementNode` further (by path, by differentiator, by content-type); multiple resolvers combine via priority
- Themes can override placement by shipping their own `placement.json`
- Distinction: alternates add more specific template names; wrappers nest the shape inside another shape
- SeeAlso: Shape, DisplayDriver, Theme
