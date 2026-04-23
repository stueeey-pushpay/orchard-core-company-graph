---
description: The component that produces shapes from a model for display, editing, and update
tags: [concept, orchardcore, display, driver, mvvm]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# DisplayDriver

### Capsule: DisplayDriver

**Invariant**
A display driver binds a model to shapes for three phases — display, build-editor, update-editor — producing an [`IDisplayResult`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Views/IDisplayResult.cs#L5) each phase.

**Example**
[`TitlePartDisplayDriver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Title/Drivers/TitlePartDisplayDriver.cs#L11) : `ContentPartDisplayDriver<TitlePart>` returns one shape for display (rendered on the front end), another for the editor (shown in admin), and validates+persists the posted values on update. Each phase can yield multiple shapes or return `null` when the phase does not apply.
//BOUNDARY: A driver returns shapes; it does not render markup. Rendering is the job of the template selected via the shape table and placement.

**Depth**
- [`IDisplayDriver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Handlers/IDisplayDriver.cs#L5)`<TModel, BuildDisplayContext, BuildEditorContext, UpdateEditorContext>` — the generic surface
- Common specialisations: [`ContentDisplayDriver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/ContentDisplayDriver.cs#L5), [`ContentPartDisplayDriver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/ContentPartDisplayDriverTPart.cs#L13)`<TPart>`, [`ContentFieldDisplayDriver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Display/ContentDisplay/ContentFieldDisplayDriver.cs#L9)`<TField>`, [`DisplayDriver`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Handlers/DisplayDriver.cs#L5)`<TModel>`
- Many drivers can contribute to the same model; their shapes combine into the final display/editor
- Drivers are registered as services by module features; enabling/disabling a feature adds or removes its drivers
- Distinction: a driver produces view intent (shapes); a placement rule decides where the shapes land
- SeeAlso: Shape, Placement, ContentPart, ContentField
