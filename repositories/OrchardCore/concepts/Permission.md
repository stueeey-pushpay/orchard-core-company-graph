---
description: A named, claim-backed authorization check that features contribute and roles grant
tags: [concept, orchardcore, permission, authorization, claims]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Permission

### Capsule: Permission

**Invariant**
A permission is a uniquely named authorization check that converts implicitly into a claim; features contribute permissions and roles grant them.

**Example**
`OrchardCore.Contents` defines `Permissions.EditContent` with a description and a category. `Administrator` and `Editor` roles are granted this permission; the framework converts it to a `Claim("Permission", "EditContent")`. Authorization handlers check the current principal has the claim before the edit action proceeds.
//BOUNDARY: Permissions are contributed by code (via [`IPermissionProvider`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Infrastructure.Abstractions/Security/Permissions/IPermissionProvider.cs#L7)), not created in the UI. The UI grants existing permissions to roles; it does not invent new ones.

**Depth**
- [`Permission`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Infrastructure.Abstractions/Security/Permissions/Permission.cs#L11): `Name` (unique, globally), `Description`, `Category`, `ImpliedBy`, `IsSecurityCritical`
- `ImpliedBy` builds a graph: holding a stronger permission implies weaker ones (e.g. `ManageContent` implies `EditContent`)
- `IsSecurityCritical` flags permissions whose misassignment is dangerous; the UI treats them with extra friction
- `IPermissionProvider` — feature-scoped provider that contributes permissions when the feature is enabled
- Implicit conversion: `Permission` → `Claim` with `ClaimType = "Permission"` and the permission name as the value
- Distinction: a permission is an authorization label; a role is a bundle that grants permissions; a feature owns the permissions it contributes
- SeeAlso: Feature, Tenant
