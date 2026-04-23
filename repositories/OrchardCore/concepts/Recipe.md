---
description: A JSON manifest of setup steps executed against a tenant to install, configure, or migrate it
tags: [concept, orchardcore, recipe, setup, deployment]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Recipe

### Capsule: Recipe

**Invariant**
A recipe is a JSON manifest of ordered steps, each handled by a registered step handler, applied to a tenant to install features, define content, or seed data.

**Example**
A `Blog.recipe.json` has steps: `feature` (enable `OrchardCore.Lists`, `OrchardCore.Html`), `ContentDefinition` (define a `BlogPost` type), `Content` (seed sample posts), `Settings` (site settings), `Themes` (enable `TheBlogTheme`). When the recipe runs, each step is dispatched to its [`IRecipeStepHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Recipes.Abstractions/Services/IRecipeStepHandler.cs#L9) by name.
//BOUNDARY: Recipes run once against a tenant; they are not incremental migrations. Re-running the same recipe typically re-applies the steps, some of which are idempotent and some not.

**Depth**
- [`RecipeDescriptor`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Recipes.Abstractions/Models/RecipeDescriptor.cs#L5) — recipe metadata (`Name`, `DisplayName`, `Description`, `Author`, `Version`, `Categories`, `Tags`, `BasePath`, `RecipeFileInfo`, `FileProvider`, `IsSetupRecipe`)
- [`IRecipeHarvester`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Recipes.Abstractions/Services/IRecipeHarvester.cs#L5) — discovers recipes from module/theme directories
- [`IRecipeExecutor`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Recipes.Abstractions/Services/IRecipeExecutor.cs#L5) — runs a recipe by iterating its steps
- `IRecipeStepHandler` — one per step type (Content, Feature, Theme, Settings, Migration, …)
- [`IRecipeMigrator`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Recipes.Abstractions/Services/IRecipeMigrator.cs#L5) — invokes a specific recipe step from inside a data migration, allowing migrations to reuse recipe semantics
- Distinction: recipes are declarative setup; migrations are imperative schema evolution
- SeeAlso: Migration, Feature, Tenant
