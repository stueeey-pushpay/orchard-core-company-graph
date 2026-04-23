---
description: A specialised module that supplies templates and assets for presentation, selected per request by priority
tags: [concept, orchardcore, theme, presentation, selector]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Theme

### Capsule: Theme

**Invariant**
A theme is a module that supplies templates and assets for presentation; the active theme is chosen per request by the highest-priority theme selector.

**Example**
A tenant enables `TheBlogTheme` for the front end and keeps `TheAdmin` for admin pages. On each request, registered [`IThemeSelector`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Theming/IThemeSelector.cs#L8) implementations return [`ThemeSelectorResult`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Theming/ThemeSelectorResult.cs#L6)s with priorities — an admin-route selector returns `TheAdmin` with high priority for admin URLs, a site-settings selector returns `TheBlogTheme` for everything else. [`ThemeManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Theming/ThemeManager.cs#L13) picks the highest-priority result.
//BOUNDARY: Themes inherit from modules ([`ThemeAttribute`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Manifest/ThemeAttribute.cs#L9) extends [`ModuleAttribute`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/Manifest/ModuleAttribute.cs#L12)). They can override templates, placement, and assets, but cannot register arbitrary services the way a module feature can.

**Depth**
- [`IThemeExtensionInfo`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement/Extensions/IThemeExtensionInfo.cs#L5) : `IExtensionInfo` — a theme is an extension flagged as a theme
- `ThemeAttribute : ModuleAttribute` — the declaration mechanism
- `IThemeSelector.GetThemeAsync()` returns `ThemeSelectorResult { Priority, ThemeName }`; `ThemeManager` picks the winner
- A theme may declare a base theme; base-theme templates and placement are inherited and can be overridden
- [`IAdminThemeService`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Admin.Abstractions/IAdminThemeService.cs#L5) resolves the admin theme independently from the site theme
- SeeAlso: Shape, Placement, Module
