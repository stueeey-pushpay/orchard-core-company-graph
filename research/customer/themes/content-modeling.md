---
description: Content modeling pain — content types, parts, fields, taxonomies, autoroute. Migration edge cases dominate the critical tier.
tags: [theme, content-model, content-type, content-part, content-field, taxonomies, autoroute]
signal_source: ../enriched/signals.csv
captured: 2026-04-23
pain_sources: 779
---

# Content modeling

Content in Orchard Core is composable by design — types reference parts, parts reference fields, records live as JSON documents with index projections computed at commit. The pain concentrates where that model crosses schema boundaries: migrations that alter part inheritance, taxonomies that need manual table surgery after an upgrade, autoroute patterns that quietly stop matching.

## Signal summary

| Metric | Value |
|---|---:|
| Pain sources | 779 |
| Critical | ~60 |
| Significant | ~210 |
| Top modules | Contents, Taxonomies, Autoroute, Migrations |

## Verbatim evidence

### Migration edge cases

> New properties added to content part via migration do not update through `IRepository` after schema update. Must use `NHibernate.ISession` to flush changes instead of standard `IRepository` workflow.
> — [so:9717003](https://stackoverflow.com/questions/9717003/orchard-cms-new-properties-not-updating-after-migration) — stackoverflow, critical, score 8

> Migration from `ContentPartRecord` to `ContentPartVersionRecord` fails to create valid draftable content parts. Existing records lack `ContentItemRecord_id` causing Orchard to create empty published versions. SQL update script to populate `ContentItemRecord_id` does not work.
> — [so:16611692](https://stackoverflow.com/questions/16611692/how-to-change-inheritance-from-contentpartrecord-to-contentpartversionrecord) — stackoverflow, critical

> Creating new Movie ContentItem with Taxonomy field fails with NHibernate `SqlCeLockTimeoutException` during `ContentItemRecord` insert. Exception occurs after successfully creating Taxonomy and terms via `IEventHandler`.
> — [so:22067588](https://stackoverflow.com/questions/22067588/null-id-in-orchard-contentmanagement-records-contentitemrecord-entry-dont-flus) — stackoverflow, critical

### Taxonomies

> Cannot create, save, or publish new Content Items associated with specific taxonomy terms, resulting in an infinite loading loop with no errors logged even in debug mode. Taxonomy migration from Orchard 1.6 to 1.7.2 requires manual table updates to fix path issues.
> — [so:20991788](https://stackoverflow.com/questions/20991788/weird-taxonomy-migration-issue-1-6-to-1-7-2-in-orchard-cms) — stackoverflow, critical, score 5

> No built-in way to filter content lists (tag cloud, taxonomy terms) by custom user permission part without modifying core `TaxonomyServices` and `TagCloud` services.
> — [so:27192263](https://stackoverflow.com/questions/27192263/orchard-cms-front-end-all-possible-content-filtering-by-user-permissions) — stackoverflow, critical

### Autoroute

> `TypeLoadException` occurs after upgrading to OrchardCore 1.5 due to missing `AutorouteStateDocument` type.
> — [gh-discussion:orchardcms/OrchardCore#12763](https://github.com/orgs/OrchardCMS/discussions/12763) — github-discussion, critical

> Orchard 1.8.1 with MySQL fails to upgrade features like `Orchard.Autoroute` and `Orchard.MediaLibrary` due to nullable type parameter dictionary error.
> — [so:24753400](https://stackoverflow.com/questions/24753400/orchard-1-8-1-installation-with-mysql) — stackoverflow, critical, score 6

> `AliasHolderUpdater` throws timeout exceptions during alias refresh when creating content items after migrating from Orchard 1.6 to 1.7.2, preventing saves from completing.
> — [so:20558727](https://stackoverflow.com/questions/20558727/orchard-alias-implementation-updater-aliasholderupdater-exception-during-alias) — stackoverflow, critical

### ContentManager / save lifecycle

> `contentManager.New<ProductPart>` throws `InvalidCastException` with null part. Cannot save `ProductPart` data through Orchard module due to content part casting failure.
> — [so:7023651](https://stackoverflow.com/questions/7023651/how-to-save-data-through-orchard-module) — stackoverflow, critical

> Programmatically saving newsletter subscriber content type data using `ContentManager` does not save the data.
> — [gh-discussion:orchardcms/OrchardCore#11298](https://github.com/orgs/OrchardCMS/discussions/11298) — github-discussion, critical

> `ISession.Save()` throws error when updating content item despite correct usage.
> — [gh-discussion:orchardcms/OrchardCore#16489](https://github.com/orgs/OrchardCMS/discussions/16489) — github-discussion, critical

> `System.InvalidOperationException`: The object to update was not found in the identity map when updating a content item entry despite matching document IDs.
> — [gh-discussion:orchardcms/OrchardCore#10281](https://github.com/orgs/OrchardCMS/discussions/10281) — github-discussion, critical

### ListPart / widgets

> `ListPart` in custom widget shows 'The page could not be found' error when clicking 'List Items' or 'Edit List Widget'. `ListWidget` does not display created Product content items.
> — [gh-discussion:orchardcms/OrchardCore#15232](https://github.com/orgs/OrchardCMS/discussions/15232) — github-discussion, critical

### Upgrade surprise

> `TryUpdateModel` not working after upgrade from 1.7 to 1.10.2. Content part properties not updating except `MediaPickerField`.
> — [so:46353484](https://stackoverflow.com/questions/46353484/orchard-1-10-2-tryupdatemodel-not-working-after-upgrade-from-1-7) — stackoverflow, critical

### Performance at scale

> Orchard 1.8 extremely slow (3–4s per page) on high-spec server with 1M+ content items due to unindexed `ContentItemVersionRecord` query.
> — [so:25508251](https://stackoverflow.com/questions/25508251/orchard-1-8-slow-sql-performance) — stackoverflow, critical

## Feature requests

- Stronger tooling around part-record migrations (draftable transitions especially)
- Built-in user-permission-aware filtering across `TaxonomyServices`/`TagCloud`
- Automatic index rebuild verification post-migration

## Recurring failure shape

1. **Schema evolution is manual and error-prone** — migrations involving part inheritance or record-type changes often need hand-written SQL on top of framework migrations.
2. **Taxonomy paths are fragile across minor-version upgrades** — manual table surgery appears repeatedly.
3. **Silent save failures** — `ContentManager.UpdateAsync` / `ISession.Save` sometimes return without error but do not persist; reporters almost always correlate with driver/handler interactions.

## Gaps

- Many *"after upgrade"* pains lack the version transition (from-X → to-Y) in the `pain_points` text — need to grep `body` in raw sources to reconstruct.
- No quantitative breakdown of 1.x vs OC 2.x proportion — the corpus mixes both; some of the taxonomy/autoroute pain is Orchard 1.x legacy and no longer reproducible on OC 2.x.

## Query replay

```sql
SELECT source_id, source_url, platform, severity,
       CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score,
       module_mentioned, pain_points
FROM read_csv('research/customer/enriched/signals.csv', header=true, all_varchar=true)
WHERE pain_points <> ''
  AND (lower(pain_points) LIKE '%content type%' OR lower(pain_points) LIKE '%content part%'
    OR lower(pain_points) LIKE '%content item%' OR lower(pain_points) LIKE '%taxonom%'
    OR lower(pain_points) LIKE '%autoroute%' OR lower(pain_points) LIKE '%content field%')
ORDER BY CASE severity WHEN 'critical' THEN 4 WHEN 'significant' THEN 3 WHEN 'minor' THEN 2 ELSE 1 END DESC,
         score DESC
LIMIT 50;
```
