---
description: The runtime sequence that turns a ContentItem into rendered HTML — drivers produce shapes, placement positions them, the shape engine renders them
tags: [flow, orchardcore, display, rendering, drivers, placement, shapes]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Display Pipeline Flow

How a [`ContentItem`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/ContentItem.cs#L8-L80) becomes HTML: drivers contribute shapes, placement rules position them, the shape engine renders them through the active theme's templates.

## Why This Matters

The pipeline decouples *what to render* (drivers) from *where to render it* (placement) from *how to render it* (shape bindings + templates). Understanding it is the cost of entry for extending display in any non-trivial way.

| Without the pipeline | With the pipeline |
|---------------------|-------------------|
| Drivers would need to know about zones, layout, theme templates | Drivers just return shapes; placement rules and themes handle the rest |
| Themes could only override one monolithic template | Themes override any shape at any level of specificity via alternates |
| Modules couldn't contribute fragments to pages owned by other modules | Any module can add a driver that places a shape into a content item's display |

## Trigger

An MVC entry point requests display of a `ContentItem`. Evidence of entry points in the indexed source:
- [`DisplayContentItemViewComponent`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/ViewComponents/DisplayContentItemViewComponent.cs#L8-L42).[`InvokeAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/ViewComponents/DisplayContentItemViewComponent.cs#L24-L41)`(contentItemId, displayType)` — the view-component path, invoked from Razor via `@await Component.InvokeAsync("DisplayContentItem", ...)`
- Razor helper extension [`ContentOrchardRazorHelperExtensions`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/Razor/OrchardRazorHelperExtensions.cs#L14-L102)`.DisplayAsync(...)` — called from views
- Controller actions in modules that render content (e.g. the Contents module's admin display)

All paths resolve [`IContentItemDisplayManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/IContentItemDisplayManager.cs#L10-L15) and call [`BuildDisplayAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/IContentItemDisplayManager.cs#L12).

## Stages

### 1. Entry — BuildDisplayAsync invoked

**Actor**: [`ContentItemDisplayManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentItemDisplayManager.cs#L21-L192)` : `[`BaseDisplayManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/BaseDisplayManager.cs#L7-L76)`, IContentItemDisplayManager`
**Action**: Caller invokes [`BuildDisplayAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentItemDisplayManager.cs#L45-L99)`(contentItem, updater, displayType, groupId)`. The manager looks up the [`ContentTypeDefinition`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Metadata/Models/ContentTypeDefinition.cs#L6-L45), reads its stereotype if any, and computes `actualShapeType` — `"Content"` (or the stereotype), suffixed with `_<DisplayType>` when the display type is not `Detail`.
**Output**: `actualShapeType` + `actualDisplayType` resolved.
**Failure**: Unknown content type — throws `NullReferenceException` with message `"Content Type {ContentType} does not exist."`

### 2. Root shape constructed

**Actor**: `ContentItemDisplayManager` (using [`BaseDisplayManager.CreateContentShapeAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/BaseDisplayManager.cs#L65-L75))
**Action**: Creates the root shape as a [`ZoneHolding`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Zones/ZoneHolding.cs#L18-L53)`<`[`IShapeFactory`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/IShapeFactory.cs#L9-L58)`>` with a `ContentZone` creator, attaches `ContentItem` and `Stereotype` as shape properties, sets `metadata.DisplayType`, and bulk-adds cached alternates from [`ContentItemAlternatesFactory`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentItemAlternatesFactory.cs#L9-L113)`.GetDisplayAlternates(stereotype, hasStereotype, displayType, shapeType, contentType)`.
**Output**: Root [`IShape`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/IShape.cs#L13-L23) with `Metadata.Type`, `Metadata.DisplayType`, `Metadata.Alternates` populated.
**Failure**: n/a — shape creation is infallible in this path.

### 3. Placement resolvers bound

**Actor**: [`BaseDisplayManager.BindPlacementAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/BaseDisplayManager.cs#L21-L36)`(context)`
**Action**: For each registered [`IShapePlacementProvider`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/IShapePlacementProvider.cs#L8-L16), calls `BuildPlacementInfoResolverAsync(context)` to get an [`IPlacementInfoResolver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/IPlacementInfoResolver.cs#L6-L14). The resolver chain is captured into `context.FindPlacement` (a named [`FindPlacementDelegate`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Handlers/FindPlacementDelegate.cs#L17): `(shapeType, differentiator, displayType, context) → `[`PlacementInfo`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/PlacementInfo.cs#L6-L487)) as a closure over `FindPlacementImpl`. Shape-type suffix `__<alternate>` is stripped before matching.
**Output**: [`BuildDisplayContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Handlers/BuildDisplayContext.cs#L6-L15) ready with `FindPlacement`, `Layout`, `ShapeFactory`, `Updater`.
**Failure**: A provider that throws propagates — no defensive wrapping at this stage.

### 4. Drivers invoked via handlers

**Actor**: [`ContentItemDisplayCoordinator`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/ContentItemDisplayCoordinator.cs#L17-L388)` : `[`IContentDisplayHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/IContentDisplayHandler.cs#L9-L14) (the single shipped `IContentDisplayHandler`; `ContentItemDisplayManager` iterates `IEnumerable<IContentDisplayHandler>._handlers` as a design allowance for third-party handlers, but in the base source only the coordinator is registered).
**Action**: For each [`BuildDisplayAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/ContentItemDisplayCoordinator.cs#L42-L181) invocation, the coordinator:

1. Iterates [`IContentDisplayDriver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/IContentDisplayDriver.cs#L5) instances (content-item-level drivers). Each returns an [`IDisplayResult`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Views/IDisplayResult.cs#L5-L9) (typically a [`ShapeResult`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Views/ShapeResult.cs#L11-L478)), which is immediately applied via `result.ApplyAsync(context)`.
2. Iterates the content type's parts. For each part, resolves the relevant [`IContentPartDisplayDriver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/IContentPartDisplayDriver.cs#L7-L12)s via [`IContentPartDisplayDriverResolver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/IContentPartDisplayDriverResolver.cs#L3-L7)`.GetDisplayModeDrivers(partType, displayMode)` and invokes `BuildDisplayAsync(part, typePartDefinition, context)` on each — these part drivers run against the **original** `BuildDisplayContext`.
3. For "dynamic" parts (raw [`ContentPart`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/ContentPart.cs#L3) type where `partTypeName != contentTypePartDefinition.ContentTypeDefinition.Name`): creates a custom part shape (`ContentPart` or `ContentPart_<DisplayType>`) whose inner zone holding uses a zone named `"Zone"` (not `"ContentZone"`), sets `Differentiator(partName)` / `Name(partName)` / `Location("Content")`, attaches `contentPartShape.Properties[partTypeName] = part.Content` and `contentPartShape.Properties["ContentItem"] = part.ContentItem` (templates rely on these), and **swaps `context` to a new `BuildDisplayContext(contentPartShape, ...)`** for the field loop that follows. After the field loop, context is restored to `tempContext`.
4. Iterates fields within each part on the (possibly-swapped) context, invoking per-field [`IContentFieldDisplayDriver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/IContentFieldDisplayDriver.cs#L7-L12)s through [`IContentFieldDisplayDriverResolver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/IContentFieldDisplayDriverResolver.cs#L3-L7).

**Output**: Zero or more `IDisplayResult`s applied into the root shape's zones.
**Failure**: Each driver call is wrapped in `try { ... } catch (Exception ex) when (!ex.IsFatal())` with `ex.LogException(_logger, ..., nameof(BuildDisplayAsync))`. A single misbehaving driver is logged and the pipeline continues — it does not break the whole render.

### 5. Placement applied per result

**Actor**: [`ShapeResult.ApplyImplementationAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Views/ShapeResult.cs#L264-L373)
**Action**: For each `ShapeResult` returned by a driver:

- **Seeds `_defaultLocation` from the context**: if the driver set no default location AND `context.DefaultZone` is not empty, `_defaultLocation = `[`PlacementInfo.FromLocation`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/PlacementInfo.cs#L195-L208)`(context.DefaultZone)`. This is why dynamic-part wrapping (stage 4 step 3) can assign `Location("Content")` and have child shapes fall back to a parent-controlled zone.
- Calls `context.FindPlacement(shapeType, differentiator, displayType, context)` to resolve a `PlacementInfo` from the resolver chain (resolvers are combined via [`PlacementInfoExtensions.Combine`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/PlacementInfoExtensions.cs#L14-L53)).
- If the driver specified display-type-specific locations (`Location("Summary", "Header:1")` etc.), applies them to `_defaultLocation`.
- If placement *was* resolved, merges in the driver's defaults via `placement.WithDefaults(_defaultLocation, context.DefaultPosition)` (driver defaults fill unset zones on the resolved placement). If placement *was not* resolved, the driver's `_defaultLocation` becomes the placement directly (with `WithDefaults(null, context.DefaultPosition)` applied only when a default position needs attaching); if neither exists, [`PlacementInfo.Empty`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/PlacementInfo.cs#L39) is used.
- Early-returns on any of **four** skip conditions:
  - `placement.IsHidden()` returns true
  - shape *has* group constraints AND the requested group (`context.GroupId ?? ""`) isn't in `_groupIds`
  - shape has *no* group constraints AND `context.GroupId` is non-empty (context demands a group, shape didn't declare one)
  - the shape's render predicate (`_renderPredicateAsync`) evaluates to false
- Otherwise builds the child shape and adds it into the correct zone/position within the root shape.

**Output**: Root shape populated with child shapes placed into zones at the resolved positions.
**Failure**: Any of the four skip conditions (hidden, group-mismatch, group-missing-vs-demanded, predicate-false) silently drops the shape — they aren't failures. This is intended: placement is how you *turn things off*.

### 6. Root shape returned

**Actor**: `ContentItemDisplayManager.BuildDisplayAsync`
**Action**: Returns `context.Shape` (the root `IShape`) to the caller.
**Output**: The fully populated shape tree — no HTML yet.
**Failure**: n/a.

### 7. Shape rendered to HTML

**Actor**: [`DisplayHelper`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Implementation/DisplayHelper.cs#L6-L104)`.`[`ShapeExecuteAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Implementation/DisplayHelper.cs#L63-L91)`(IShape)` → [`DefaultHtmlDisplay`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Implementation/DefaultHtmlDisplay.cs#L12-L310)`.`[`ExecuteAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Implementation/DefaultHtmlDisplay.cs#L40-L184)`(`[`DisplayContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Implementation/DisplayContext.cs#L3-L21)`)`
**Action**: The caller (a Razor view, typically via `@await DisplayAsync(Model)` which routes through `DisplayHelper`) writes the shape. `DefaultHtmlDisplay.ExecuteAsync`:

1. Short-circuits if the shape is null/empty, a [`PositionWrapper`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/PositionWrapper.cs#L8-L78), or already `IHtmlContent`.
2. Resolves the theme-scoped [`ShapeTable`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/ShapeTable.cs#L3-L13) via [`IThemeManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Theming/IThemeManager.cs#L5-L8)`.GetShapeTableAsync(_shapeTableManager)`.
3. Fires the "displaying" event chain: global [`IShapeDisplayEvents`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Implementation/IShapeDisplayEvents.cs#L3-L11)`.DisplayingAsync`, then shape descriptor `DisplayingAsync`, then `shape.Metadata.Displaying`.
4. **Cache-hit short-circuit**: if a `Displaying` handler (e.g. [`DynamicCacheShapeDisplayEvents`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.DynamicCache/EventHandlers/DynamicCacheShapeDisplayEvents.cs#L14-L146)) populated `displayContext.ChildContent`, the rendered content is adopted onto `shape.Metadata.ChildContent` and the remaining binding lookup/invocation is skipped — processing jumps to wrappers.
5. Fires the "processing" event chain (only when `ChildContent == null`): shape descriptor `ProcessingAsync` (before binding lookup), then — after `GetShapeBindingAsync` — `shape.Metadata.ProcessingAsync` (before invocation).
6. Calls `GetShapeBindingAsync(type, alternates, shapeTable)` — walks the alternates chain most-specific first; for each candidate segment, queries each [`IShapeBindingResolver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/IShapeBindingResolver.cs#L10-L13) (e.g. [`TemplatesShapeBindingResolver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Templates/Services/TemplatesShapeBindingResolver.cs#L11-L76), [`AdminTemplatesShapeBindingResolver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Templates/Services/AdminTemplatesShapeBindingResolver.cs#L11-L77)) first, then falls back to `shapeTable.Bindings` for that segment. On miss, strips the rightmost `__<segment>` via `TryGetParentShapeTypeName` and repeats — so `Content_Summary__Article__Post` degrades to `Content_Summary__Article` then `Content_Summary`, not a single jump. No binding found on any segment → `InvalidOperationException` with message `"The shape type '{Type}' is not found for the theme '{Theme}'"` (theme name is `theme?.Id`).
7. Invokes the binding, which dispatches to an [`IShapeTemplateViewEngine`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/ShapeTemplateStrategy/IShapeTemplateViewEngine.cs#L6-L10) ([`RazorShapeTemplateViewEngine`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Razor/RazorShapeTemplateViewEngine.cs#L17-L152) for `.cshtml`) or to an attribute-bound shape method. The engine's rendering output becomes `shape.Metadata.ChildContent`.
8. Applies wrappers: each wrapper type is resolved as its own shape binding and renders with the current `ChildContent` as input; `shapeMetadata.Wrappers.Clear()` after application to prevent the child content from re-rendering them.
9. Fires the "displayed" event chain: global `IShapeDisplayEvents.DisplayedAsync`, then descriptor `DisplayedAsync`, then `shape.Metadata.Displayed`. The global and descriptor handlers also propagate `ChildContent` reassignments back onto `shape.Metadata.ChildContent` — a handler can replace the rendered content (e.g. wrap it for caching) and subsequent handlers see the new value.
10. `finally` — fires global `IShapeDisplayEvents.DisplayingFinalizedAsync` only. There is no descriptor or metadata equivalent of this event; it is the last chance to clean up regardless of whether rendering succeeded (used e.g. by `DynamicCacheShapeDisplayEvents` for cache-scope bookkeeping).

**Output**: `IHtmlContent` — the rendered fragment.
**Failure**: Missing shape binding throws `InvalidOperationException`. Alternates without a matching template fall through to the base type; a base type without any binding is the error.

## Termination

The `IHtmlContent` returned from `DefaultHtmlDisplay.ExecuteAsync` is written into the MVC response body by whichever view host started the render. The pipeline does not write to the response directly — it produces a shape, and the render consumer is responsible for emitting it.

## Flow Diagram

```mermaid
sequenceDiagram
    participant VC as Entry<br/>(view component / helper)
    participant Mgr as ContentItemDisplayManager
    participant Coord as ContentItemDisplayCoordinator
    participant Drv as Display Drivers<br/>(Content / Part / Field)
    participant Place as ShapeResult + PlacementResolvers
    participant Rend as DefaultHtmlDisplay + ShapeTable + Engine

    VC->>+Mgr: BuildDisplayAsync(item, displayType)
    Note over Mgr: Create root shape as ZoneHolding<br/>BindPlacementAsync wires resolver chain
    Mgr->>+Coord: handlers.InvokeAsync

    loop per driver (content, then per part, then per field)
        Coord->>+Drv: BuildDisplayAsync
        Drv-->>-Coord: IDisplayResult (ShapeResult)
        Coord->>+Place: ApplyAsync
        Note over Place: FindPlacement → merge defaults →<br/>check 4 skip conditions<br/>(hidden, group-mismatch,<br/>context-demands-group, predicate)
        Place-->>-Coord: placed or skipped
    end

    Coord-->>-Mgr: complete
    Mgr-->>-VC: root IShape

    VC->>+Rend: DisplayAsync(Model)
    alt cache hit — Displaying handler set ChildContent
        Note over Rend: skip binding lookup and invoke,<br/>jump straight to wrappers
    else normal render
        Note over Rend: Displaying → Processing (descriptor) →<br/>binding lookup via alternate chain →<br/>Processing (metadata) → invoke →<br/>wrappers → Displayed
    end
    Rend-->>-VC: IHtmlContent
    Note over Rend: finally — DisplayingFinalizedAsync (global only)

    %% MEANING: Drivers contribute shapes; placement positions them; renderer produces HTML
    %% GOTCHA: Each driver call wraps in try/catch (!IsFatal). One bad driver does not break the pipeline
    %% GOTCHA: Alternate fallback walks segment chain by stripping rightmost __X — not a single jump
    %% GOTCHA: Cache-hit short-circuit skips descriptor Processing, binding lookup, metadata Processing, and invoke
```

## Error Handling

| Error | Behaviour |
|-------|-----------|
| Content type doesn't exist | `NullReferenceException` from [`BuildDisplayAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentItemDisplayManager.cs#L45-L99) — pipeline aborts at stage 1 |
| Driver throws (non-fatal) | Caught in [`ContentItemDisplayCoordinator`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/ContentItemDisplayCoordinator.cs#L17-L388), logged via `ex.LogException(...)`, other drivers continue |
| Driver throws (fatal — `OutOfMemoryException`, etc.) | `when (!ex.IsFatal())` filter lets fatal exceptions propagate |
| [`IShapePlacementProvider`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/IShapePlacementProvider.cs#L8-L16) throws during [`BindPlacementAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/BaseDisplayManager.cs#L21-L36) | Propagates — not caught |
| No placement resolved | Falls back to driver's default `Location(...)`; if neither, [`PlacementInfo.Empty`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/PlacementInfo.cs#L39) |
| Placement hidden / group mismatch / context-demands-group / predicate false | Shape silently skipped — this is the intended "turn off" mechanism |
| Shape binding not found | `InvalidOperationException` from [`DefaultHtmlDisplay.ExecuteAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Implementation/DefaultHtmlDisplay.cs#L40-L184) — the request fails |

## Verification

| Environment | How |
|-------------|-----|
| Source | [`ContentItemDisplayManager.BuildDisplayAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentItemDisplayManager.cs#L45-L99) shows the four phases explicitly: shape creation → `BindPlacementAsync` → `handlers.InvokeAsync` → return. Step through [`ContentItemDisplayCoordinator.BuildDisplayAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/ContentItemDisplayCoordinator.cs#L42-L181) for the driver loop, [`ShapeResult.ApplyImplementationAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Views/ShapeResult.cs#L264-L373) for placement application, [`DefaultHtmlDisplay.ExecuteAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Implementation/DefaultHtmlDisplay.cs#L40-L184) for rendering. |
| Running tenant | Enable the MiniProfiler module — it registers `ShapeStep : IShapeDisplayEvents` which surfaces `DisplayingAsync`/`DisplayedAsync` timing per shape in the profiler UI, making the render sequence observable without a debugger. |
| Debugging placement | If a driver's shape isn't appearing: check the tenant's effective `placement.json` (theme can override module placement), verify the driver's `Location("...")` call, inspect `context.FindPlacement` by breakpoint in `ShapeResult.ApplyImplementationAsync`. |
| Debugging rendering | "Shape type X not found" from `DefaultHtmlDisplay` — the binding is missing. Verify template file naming matches shape alternates (most specific first), check [`ShapePlacementParsingStrategy`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Descriptors/ShapePlacementStrategy/ShapePlacementParsingStrategy.cs#L12-L140) loaded the theme's templates, confirm theme manager resolved the active theme. |

## Related

- [ContentItem](../concepts/ContentItem.md) — what goes in
- [DisplayDriver](../concepts/DisplayDriver.md) — what produces shapes
- [Shape](../concepts/Shape.md) — the intermediate form
- [Placement](../concepts/Placement.md) — the positioning rules
- [Theme](../concepts/Theme.md) — the template source

*The pipeline produces a shape; the render consumer produces the HTML. Keeping those separate is why the same content renders differently across themes, display types, and hosts without any driver change.*
