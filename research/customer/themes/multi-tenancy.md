---
description: Multi-tenancy pain — App_Data persistence, cross-tenant identity, shared data-protection keys, per-tenant IIS isolation. Operational not architectural.
tags: [theme, multi-tenancy, tenant, shell, data-protection]
signal_source: ../enriched/signals.csv
captured: 2026-04-23
pain_sources: 203
---

# Multi-tenancy

Tenants work — at the architectural level. The pain surface is *operational*: persisting `App_Data` across deploys, sharing data-protection keys for cross-tenant SSO, keeping the file-based tenant configuration intact in Azure App Service, and running multiple tenants under IIS with distinct app pools.

## Signal summary

| Metric | Value |
|---|---:|
| Pain sources | 203 |
| Critical | 28 |
| Significant | 79 |
| Top modules | Multi-tenancy, DataProtection, Commerce, Display |

## Verbatim evidence

### App_Data durability across deploys

> Unable to keep App_Data (tenant.json, ContentDefinition.json, media files) in project after switching to .NET 6 and Orchard Core 1.2.1, causing website startup failure when Content root path is set to Website project. Recipes did not work in version 1.0.0 for maintaining content in version control.
> — [gh-discussion:orchardcms/OrchardCore#11018](https://github.com/orgs/OrchardCMS/discussions/11018) — github-discussion, critical, score 8

> `tenants.json` and tenant `appsettings.json` files are inexplicably disappearing from App_Data in Azure App Service, causing tenants to 404 and requiring manual restoration from backups.
> — [gh-discussion:orchardcms/OrchardCore#15940](https://github.com/orgs/OrchardCMS/discussions/15940) — github-discussion, critical

> Cannot exclude App_Data folder from publishing process, causing tenant data and `tenants.json` to be overwritten.
> — [gh-discussion:orchardcms/OrchardCore#12487](https://github.com/orgs/OrchardCMS/discussions/12487) — github-discussion, critical

### Cross-tenant identity / SSO

> Cannot share data protection keys between tenants for Single Sign-On.
> — [gh-discussion:orchardcms/OrchardCore#12356](https://github.com/orgs/OrchardCMS/discussions/12356) — github-discussion, critical

> No secure mechanism like `TempData` to pass authentication data between tenants without URL disclosure.
> — [gh-discussion:orchardcms/OrchardCore#10491](https://github.com/orgs/OrchardCMS/discussions/10491) — github-discussion, critical

### Host isolation under IIS

> Cannot create separate app pools and web sites in IIS for multi-tenant Orchard Core sites because they run under one process. Unclear how to automate tenant creation with specific domain names for IIS. Unclear how to setup load balancing across multiple servers with shared APP_DATA. Unclear how to assign specific tenants to specific servers.
> — [gh-discussion:orchardcms/OrchardCore#11513](https://github.com/orgs/OrchardCMS/discussions/11513) — github-discussion, critical

### Tenant creation / lifecycle

> Creating a tenant with a name starting with '4' caused all tenants to crash with XML parsing errors due to invalid tenant name handling.
> — [so:10675019](https://stackoverflow.com/questions/10675019/orchard-cms-multi-tenancy-crash-beware) — stackoverflow, critical

> Application hangs indefinitely on 'This tenant is currently initializing' message after cooking recipe and setup.
> — [so:49435025](https://stackoverflow.com/questions/49435025/asp-net-orchard-cms-hangs-after-cooking-recipe) — stackoverflow, critical

> SQL Server CE `.sdf` files copied to App_Data at runtime are not loaded by running application. New tenant databases only work after IIS restart, breaking dynamic tenant creation workflow.
> — [so:30994697](https://stackoverflow.com/questions/30994697/adding-sql-server-ce-files-in-app-data-folder-at-runtime) — stackoverflow, critical

### Resource usage at scale

> Extremely high memory usage with many `System.String`, `System.Byte[]`, and OrchardCore objects despite only 380 active tenants.
> — [gh-discussion:orchardcms/OrchardCore#13826](https://github.com/orgs/OrchardCMS/discussions/13826) — github-discussion, critical

### Upgrade-time tenant breakage

> Cannot access a closed Stream error occurs when updating from Orchard Core 2.0.2 to 2.1.0 during tenant settings reload.
> — [gh-discussion:orchardcms/OrchardCore#17101](https://github.com/orgs/OrchardCMS/discussions/17101) — github-discussion, critical

### ShellHost / ShellScope friction

> Remote tenant data access using `ShellHost`/`ShellScope` causes multiple problems. Single shared tenant-aware database with central data access control is difficult to implement safely.
> — [gh-discussion:orchardcms/OrchardCore#9944](https://github.com/orgs/OrchardCMS/discussions/9944) — github-discussion, critical

### Shape table per-tenant drift

> Custom shapes are not loaded into `ShapeTable` after application pool recycle in certain tenants.
> — [gh-discussion:orchardcms/OrchardCore#18342](https://github.com/orgs/OrchardCMS/discussions/18342) — github-discussion, critical

## Feature requests

- First-class mechanism to persist `App_Data` through CI/CD (referenced repeatedly)
- Cross-tenant SSO recipe / shared data-protection key story
- Per-tenant IIS app-pool isolation guidance (current one-process model limits deploy strategies)
- Central data-access pattern for shared-database multi-tenancy

## Recurring failure shape

1. **File-system durability vs deploy-over-everything** — `App_Data` contains tenant truth; every deploy strategy that re-creates the file system risks erasing tenants.
2. **Cross-tenant boundaries** — SSO, data-protection keys, session state, all break at the tenant boundary without explicit wiring.
3. **Single-process model** — limits how tenants can be isolated at the OS/IIS level.
4. **Tenant lifecycle edge cases** — name validation, initial recipe hangs, dynamic DB adds.

## Gaps

- No data on what % of users run 1 tenant vs 10 vs 100+ vs 1000+. Scale-based pain is likely under-represented in the public corpus.
- Private enterprise multi-tenant deployments (Pushpay, DotNest) don't surface in public channels.

## Query replay

```sql
SELECT source_id, source_url, platform, severity,
       CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score,
       module_mentioned, pain_points
FROM read_csv('research/customer/enriched/signals.csv', header=true, all_varchar=true)
WHERE pain_points <> ''
  AND (lower(pain_points) LIKE '%tenant%'
    OR lower(pain_points) LIKE '%multi-tenant%'
    OR lower(pain_points) LIKE '%multitenant%')
ORDER BY CASE severity WHEN 'critical' THEN 4 WHEN 'significant' THEN 3 WHEN 'minor' THEN 2 ELSE 1 END DESC,
         score DESC LIMIT 50;
```
