---
description: The sandboxed template language used for templates, shapes, and content — extended via custom filters and tags
tags: [concept, orchardcore, liquid, templating, fluid]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Liquid

### Capsule: Liquid

**Invariant**
Liquid is the sandboxed template language; OrchardCore parses it via Fluid and extends it with custom filters, tags, and shape-aware rendering.

**Example**
A theme template writes `{{ Model.TitlePart.Title | shape_render }}` to render a shape returned by a driver. A content template uses `{% shape "SocialButtons" type: "twitter" %}` to compose a shape inline. Custom filters — `localize`, `append_version`, `sanitize_html` — are registered per feature and become available in every template that feature's tenant can reach.
//BOUNDARY: Liquid is sandboxed: templates cannot invoke arbitrary C# code. Extension happens through registered filters and tags, not by embedding host code.

**Depth**
- Built on Fluid ([`LiquidViewParser`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement.Liquid/LiquidViewParser.cs#L11) : `FluidParser`); OC adds its own parser, tags, filters, and template lookup
- [`ILiquidFilter`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Liquid.Abstractions/ILiquidFilter.cs#L6) — feature-contributed filters (e.g. [`ShapeRenderFilter`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement.Liquid/Filters/ShapeRenderFilter.cs#L8), [`SanitizeHtmlFilter`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement.Liquid/Filters/SanitizeHtmlFilter.cs#L8), [`AppendVersionFilter`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement.Liquid/Filters/AppendVersionFilter.cs#L9))
- Custom tags include [`CacheTag`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement.Liquid/Cache/CacheTag.cs#L13) (output caching), `shape` (shape composition), and tag helpers that bridge to MVC
- [`LiquidViewTemplate`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement.Liquid/LiquidViewTemplate.cs#L24) — renders `.liquid` views; Razor and Liquid coexist and can call each other
- Placement and display both work unchanged with Liquid templates — a template is just another way to render a shape
- Distinction: Razor (`.cshtml`) gets full access to C#; Liquid (`.liquid`) is sandboxed and extensible through filters/tags
- SeeAlso: Shape, DisplayDriver, Theme
