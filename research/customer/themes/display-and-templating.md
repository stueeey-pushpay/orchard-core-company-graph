---
description: Display & templating pain — shapes, placement, Liquid/Razor templates, themes, alternates. The single largest pain surface in public feedback.
tags: [theme, display, templating, shapes, placement, liquid, razor, themes]
signal_source: ../enriched/signals.csv
captured: 2026-04-23
pain_sources: 915
---

# Display & templating

The largest pain surface. Users struggle with the three-layer separation that makes Orchard Core's rendering powerful — drivers produce shapes, placement decides where they land, templates render them — because every failure mode can look like a template bug when it's actually a placement bug, a driver bug, or a ShapeTable caching issue. Symptoms are *"shape didn't render"*, *"template not picked up"*, *"alternate ignored"*, *"works in debug, broken in production"*.

## Signal summary

| Metric | Value |
|---|---:|
| Pain sources | 915 |
| Critical severity | ~80 |
| Significant | ~240 |
| Platforms | stackoverflow (~430), github-discussion (~350), github-issue (~100), reddit/hn (~35) |
| Top modules mentioned | Display, Liquid, Themes, Contents, Templates |

## Verbatim evidence

### Shape not rendering despite correct setup

> Custom `TradeItemPart` added to content type is not displayed despite proper `placement.info` and no compilation errors.
> — [so:13238123](https://stackoverflow.com/questions/13238123/orchard-cms-content-part-not-displayed) — stackoverflow, critical, score 6

> Display method in `BodyPartDriver` not invoked after adding custom theme. New pages and home page do not render with custom theme based on `TheThemeMachineResponsive`. Empty `placement.info` file inherited from base theme causes rendering issues.
> — [so:35339269](https://stackoverflow.com/questions/35339269/orchard-cms-why-display-function-in-bodypartdriver-is-not-getting-invoked-after) — stackoverflow, critical, score 2

> Custom shapes are not loaded into `ShapeTable` after application pool recycle in certain tenants.
> — [gh-discussion:orchardcms/OrchardCore#18342](https://github.com/orgs/OrchardCMS/discussions/18342) — github-discussion, critical

> Exception `Shape type UserMenu not found` prevents access to admin dashboard despite following documentation and tutorials.
> — [gh-discussion:orchardcms/OrchardCore#9603](https://github.com/orgs/OrchardCMS/discussions/9603) — github-discussion, critical

### Theme inheritance / copy breakage

> Copying Bootstrap theme results in `object not set to an instance of an object` error in `Views/User.cshtml` when using the new theme unchanged. Changing namespaces from Bootstrap to new theme name does not resolve the error.
> — [so:22064388](https://stackoverflow.com/questions/22064388/making-a-copy-of-bootstrap-theme-using-orchard-cms) — stackoverflow, critical

> Admin theme fails on Windows IIS 10 with hidden left menu and unusable admin options, works fine locally.
> — [gh-discussion:orchardcms/OrchardCore#10272](https://github.com/orgs/OrchardCMS/discussions/10272) — github-discussion, critical

### Liquid / Razor specifics

> `BaseUrl` is no longer exposed as Fluid value in Liquid after upgrade to `1.0.0-rc2-16010`, breaking `{{Site.BaseUrl | raw}}`.
> — [gh-discussion:orchardcms/OrchardCore#8971](https://github.com/orgs/OrchardCMS/discussions/8971) — github-discussion, critical

> Custom module Razor page views work in IDE debugging but fail to load when deployed to Docker.
> — [gh-discussion:orchardcms/OrchardCore#8767](https://github.com/orgs/OrchardCMS/discussions/8767) — github-discussion, critical

> `TemplateUserLostPassword.cshtml` override works locally but fails when deployed to production.
> — [gh-discussion:orchardcms/OrchardCore#11013](https://github.com/orgs/OrchardCMS/discussions/11013) — github-discussion, critical

### Driver / lifecycle surprises

> Non-rendered fields/parts in admin edit/create mode are still updated on save, overriding existing secret field values despite placement rules or templates.
> — [gh-discussion:orchardcms/OrchardCore#14552](https://github.com/orgs/OrchardCMS/discussions/14552) — github-discussion, critical

> Custom `DisplayDriver<User>` conflicts with `OrchardCore.Users` module, breaking email verification buttons. Cannot override `UserButtons.cshtml` or replace `IDisplayDriver<IUser>` implementation. Scoped service replacement results in both drivers being used.
> — [gh-discussion:orchardcms/OrchardCore#10108](https://github.com/orgs/OrchardCMS/discussions/10108) — github-discussion, critical

> Setting `Shape` to null in `BuildDisplayShape` causes side effects like wrong pager count and `View(null)` exceptions. Had to modify `BuildDisplayContext` source code to enable `Shape=null` skipping approach.
> — [so:37684524](https://stackoverflow.com/questions/37684524/how-to-skip-displaying-a-content-item-in-orchard-cms) — stackoverflow, critical

### Upgrade-time rendering breakage

> Shape display throws `NotImplementedException` in `PositionWrapper.get_Items()` after upgrading from 1.8.3 to 2.1.7 when rendering content item with `BagPart` containing `FlowPart` content items.
> — [gh-discussion:orchardcms/OrchardCore#17944](https://github.com/orgs/OrchardCMS/discussions/17944) — github-discussion, critical

> After upgrading from .NET 5 to .NET 6, solution builds but won't run with errors about missing Microsoft and System namespaces in Razor views.
> — [gh-discussion:orchardcms/OrchardCore#14614](https://github.com/orgs/OrchardCMS/discussions/14614) — github-discussion, critical

### Performance: pathological shape trees

> Pages generate over 50MB HTML source due to `shapeTracingMetadataHost` objects causing slow loading and high CPU usage. Custom theme's `Document.cshtml` causes out of memory errors when rendering `Model.Tail`.
> — [gh-discussion:orchardcms/OrchardCore#8032](https://github.com/orgs/OrchardCMS/discussions/8032) — github-discussion, critical

## Feature requests

Explicit unmet functionality in this area (see [`../enriched/views/feature-requests.csv`](../enriched/views/feature-requests.csv) filtered to display/Liquid module):

- Richer alternate resolution debugging — many reports of "alternate is ignored" with no visible reason
- Deterministic `ShapeTable` rebuild after feature toggle (several reports of stale shapes)
- First-class override patterns for driver-supplied shapes (without whole-driver replacement)

## Recurring failure shape

Across the 915 sources, four sub-patterns dominate:

1. **Silent placement mismatch** — template exists, driver runs, placement rule doesn't match. No error, just nothing rendered.
2. **Environment-dependent rendering** — works in IDE/local, breaks on IIS/Docker/Linux. Usually path casing, assembly binding, or Razor compilation differences.
3. **Theme inheritance fragility** — copying/extending a theme often surfaces null reference errors in base views (commonly `User.cshtml`).
4. **Upgrade breakage on deep shape trees** — `BagPart` + `FlowPart` combinations frequently regress across minor versions.

## Gaps

- **Root cause classification** isn't in the data. We see *symptoms* reported by users; we don't know how many were placement bugs vs driver bugs vs theme-chain bugs vs caching bugs.
- **Resolution outcome** — for Stack Overflow, we can see if a question has an accepted answer but not whether the asker's problem was solved.
- **Time-to-fix on GitHub** is computable from `first_response_days`/`resolution_days` in [`../raw/github-issues.csv`](../raw/github-issues.csv) but not aggregated here.

## Query replay

```sql
SELECT source_id, source_url, platform, severity,
       CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score,
       module_mentioned, pain_points
FROM read_csv('research/customer/enriched/signals.csv', header=true, all_varchar=true)
WHERE pain_points <> ''
  AND (lower(pain_points) LIKE '%shape%' OR lower(pain_points) LIKE '%placement%'
    OR lower(pain_points) LIKE '%liquid%' OR lower(pain_points) LIKE '%razor%'
    OR lower(pain_points) LIKE '%template%' OR lower(pain_points) LIKE '%theme%'
    OR lower(pain_points) LIKE '%display%')
ORDER BY CASE severity WHEN 'critical' THEN 4 WHEN 'significant' THEN 3 WHEN 'minor' THEN 2 ELSE 1 END DESC,
         score DESC
LIMIT 50;
```
