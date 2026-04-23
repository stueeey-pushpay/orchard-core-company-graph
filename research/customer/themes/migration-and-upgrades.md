---
description: Migration & upgrade pain — 1.x legacy, .NET major version bumps, minor-version OC upgrades. Schema changes tend to require hand-written SQL on top of framework migrations.
tags: [theme, migration, upgrade, breaking-change, dotnet-upgrade]
signal_source: ../enriched/signals.csv
captured: 2026-04-23
pain_sources: 227
---

# Migration & upgrades

Two overlapping histories here: Orchard 1.x → Orchard Core (big, rare, mostly irreversible) and minor-version OC → OC upgrades (small, frequent, usually fine until they aren't). The corpus mixes both. Pain concentrates on content-part record inheritance changes, autoroute/taxonomy path repairs, and MySQL/SQLite driver incompatibilities exposed by minor NuGet bumps.

## Signal summary

| Metric | Value |
|---|---:|
| Pain sources | 227 |
| Critical | 22 |
| Significant | ~100 |
| Top modules | Migrations, Autoroute, Taxonomies, Contents |

## Verbatim evidence

### Schema evolution requires manual SQL

> New properties added to content part via migration do not update through `IRepository` after schema update. Must use `NHibernate.ISession` to flush changes instead of standard `IRepository` workflow.
> — [so:9717003](https://stackoverflow.com/questions/9717003/orchard-cms-new-properties-not-updating-after-migration) — stackoverflow, critical, score 8

> Migration from `ContentPartRecord` to `ContentPartVersionRecord` fails to create valid draftable content parts. Existing records lack `ContentItemRecord_id` causing Orchard to create empty published versions. SQL update script to populate `ContentItemRecord_id` does not work.
> — [so:16611692](https://stackoverflow.com/questions/16611692/how-to-change-inheritance-from-contentpartrecord-to-contentpartversionrecord) — stackoverflow, critical

> String columns marked as `Unlimited()` in migrations are still limited to 4000 characters, causing truncation errors. `StringLengthMax` attribute is not recognized on models despite needing it for NHibernate handling.
> — [so:18314920](https://stackoverflow.com/questions/18314920/string-unlimited-still-limited-to-4000-characters) — stackoverflow, critical

### Taxonomy / autoroute path repair

> Cannot create, save, or publish new Content Items associated with specific taxonomy terms, resulting in an infinite loading loop. Taxonomy migration from Orchard 1.6 to 1.7.2 requires manual table updates to fix path issues.
> — [so:20991788](https://stackoverflow.com/questions/20991788/weird-taxonomy-migration-issue-1-6-to-1-7-2-in-orchard-cms) — stackoverflow, critical

> `AliasHolderUpdater` throws timeout exceptions during alias refresh when creating content items after migrating from Orchard 1.6 to 1.7.2, preventing saves from completing.
> — [so:20558727](https://stackoverflow.com/questions/20558727/orchard-alias-implementation-updater-aliasholderupdater-exception-during-alias) — stackoverflow, critical

> `TypeLoadException` occurs after upgrading to OrchardCore 1.5 due to missing `AutorouteStateDocument` type.
> — [gh-discussion:orchardcms/OrchardCore#12763](https://github.com/orgs/OrchardCMS/discussions/12763) — github-discussion, critical

### Database driver incompatibilities surface at upgrade

> Orchard 1.8.1 with MySQL fails to upgrade features like `Orchard.Autoroute` and `Orchard.MediaLibrary` due to nullable type parameter dictionary error.
> — [so:24753400](https://stackoverflow.com/questions/24753400/orchard-1-8-1-installation-with-mysql) — stackoverflow, critical, score 6

> Could not load type `MySql.Data.MySqlClient.MySqlConnectionStringBuilder` error after upgrading from RC2-15532 to RC2-15852 with Pomelo.EntityFrameworkCore.MySql 3.1.1.
> — [gh-discussion:orchardcms/OrchardCore#16117](https://github.com/orgs/OrchardCMS/discussions/16117) — github-discussion, critical

> SQLite throws `ArgumentOutOfRangeException` when calling `connection.BeginTransaction` during migrations while MySQL works fine.
> — [gh-discussion:orchardcms/OrchardCore#11102](https://github.com/orgs/OrchardCMS/discussions/11102) — github-discussion, critical

### .NET major-version bumps

> After upgrading from .NET 5 to .NET 6, solution builds but won't run with errors about missing Microsoft and System namespaces in Razor views.
> — [gh-discussion:orchardcms/OrchardCore#14614](https://github.com/orgs/OrchardCMS/discussions/14614) — github-discussion, critical

> Upgrading from Orchard Core 1.0.0 to 1.6.0 and .NET Core 3.1 to 6.0 shows setup page despite existing database.
> — [gh-discussion:orchardcms/OrchardCore#14055](https://github.com/orgs/OrchardCMS/discussions/14055) — github-discussion, critical

### Hidden state after upgrade

> `TryUpdateModel` not working after upgrade from 1.7 to 1.10.2. Content part properties not updating except `MediaPickerField`.
> — [so:46353484](https://stackoverflow.com/questions/46353484/orchard-1-10-2-tryupdatemodel-not-working-after-upgrade-from-1-7) — stackoverflow, critical

> `Script.Require('jQuery')` generates incorrect path `/Modules/Orchard.jQuery/scripts/jquery.js` instead of existing `jquery-1.8.2.min.js` after 1.5.1 to 1.6 upgrade.
> — [so:13202312](https://stackoverflow.com/questions/13202312/jquery-not-found-in-orchard-cms-admin-pages) — stackoverflow, critical

### DI resolution failures post-migration

> Unable to resolve `IContentDefinitionManager` dependency in `DataMigration` due to missing `ISignal` service, causing `AggregateException` during service validation.
> — [gh-discussion:orchardcms/OrchardCore#8502](https://github.com/orgs/OrchardCMS/discussions/8502) — github-discussion, critical

## Feature requests

- Automated pre-flight check for content-part inheritance changes before migration
- First-party migration tooling from Orchard 1.x → OC (explicit corpus gap)
- Setup-page-vs-existing-db detection hardening after framework upgrade

## Recurring failure shape

1. **Framework migration ≠ data migration** — when part inheritance or record structure changes, users must hand-roll SQL repair.
2. **NuGet drift on minor-version bumps** — database driver packages (MySQL, SQLite) lock to specific OC releases.
3. **Upgrade-then-setup-loop** — database present, but OC thinks it's unconfigured. Consistent across 1.x→OC and OC-to-OC.
4. **View engine breakage on .NET major bumps** — Razor/MVC reference errors after SDK upgrade.

## Gaps

- Corpus mixes Orchard 1.x and OC 2.x pain without clear tagging. Some cited issues are irrelevant to current OC users. Filter by `post_date` to isolate recent-version pain.
- Successful upgrades are silent in this corpus — only failures get documented.

## Query replay

```sql
SELECT source_id, source_url, platform, severity,
       CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score,
       module_mentioned, pain_points, post_date
FROM read_csv('research/customer/enriched/signals.csv', header=true, all_varchar=true)
WHERE pain_points <> ''
  AND (lower(pain_points) LIKE '%upgrad%'
    OR lower(pain_points) LIKE '%migrat%'
    OR lower(pain_points) LIKE '%breaking change%'
    OR lower(pain_points) LIKE '%1.x%')
ORDER BY CASE severity WHEN 'critical' THEN 4 WHEN 'significant' THEN 3 WHEN 'minor' THEN 2 ELSE 1 END DESC,
         score DESC LIMIT 50;
```
