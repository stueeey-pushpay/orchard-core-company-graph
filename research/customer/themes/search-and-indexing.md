---
description: Search & indexing pain — Lucene rebuild failures, Elasticsearch wiring, indexing custom types programmatically, custom data source indexing, search misconfiguration.
tags: [theme, search, lucene, elasticsearch, indexing, full-text]
signal_source: ../enriched/signals.csv
captured: 2026-04-23
pain_sources: 346
---

# Search & indexing

Lucene is the default; Elasticsearch is the escape hatch. The pain splits between index rebuild failures (indexes won't repopulate after purge) and the programmatic-indexing story (users can't add content types to indexes outside recipes, can't search external data sources, and get filtered/empty results with no logs).

## Signal summary

| Metric | Value |
|---|---:|
| Pain sources | 346 |
| Critical | ~15 |
| Significant | ~100 |
| Top modules | Lucene, Search, Search.Elasticsearch, Taxonomies |

## Verbatim evidence

### Rebuild failures

> All Search indexes fail to rebuild, with previously indexed documents no longer present. `Search.settings.xml` is not generated, only `.lock` file exists, indicating `IndexingTaskExecutor` failure. `NullReferenceException` occurs in `Orchard.Indexing.Services.IndexingTaskExecutor` during content manager operations.
> — [so:65672260](https://stackoverflow.com/questions/65672260/orchard-all-indexes-rebuild-failing) — stackoverflow, critical

> Search indexing suddenly stopped working without reason and fails to index custom fields despite trying multiple fixes like deleting index folder, reinstalling modules, and rebuilding indexes.
> — [so:16021915](https://stackoverflow.com/questions/16021915/orchard-search-indexing-issue) — stackoverflow, critical, score 5

> `InvalidCastException` occurs when altering imported content items due to JSON type mismatch in indexing.
> — [gh-discussion:orchardcms/OrchardCore#10208](https://github.com/orgs/OrchardCMS/discussions/10208) — github-discussion, critical

### Programmatic indexing

> `GetTypeDefinition()` returns null when trying to modify `TypeIndexing` settings in migration. `AlterTypeDefinition` with `TypeIndexing.Indexes` setting replaces previous indexes instead of appending. Cannot programmatically add content type to index outside of recipe files.
> — [so:34078906](https://stackoverflow.com/questions/34078906/how-can-i-add-a-content-type-to-an-index-programmatically) — stackoverflow, significant, score 5

### External data sources

> Uncertain if custom product catalog from separate SQL database can be searched/indexed via Lucene in Orchard.
> — [so:18190210](https://stackoverflow.com/questions/18190210/can-i-search-index-a-custom-datasource-in-orchard-via-lucene) — stackoverflow, significant, score 6

### Search-returns-nothing without diagnostics

> Search page shows 'Search is not configured' despite correct Lucene index and permission setup. `SearchSettings.SearchIndex` is null in `SearchController`.
> — [gh-discussion:orchardcms/OrchardCore#10600](https://github.com/orgs/OrchardCMS/discussions/10600) — github-discussion, critical

> Lucene module causing errors after uninstall/reinstall; getting 'You need to enable an index implementation module like Lucene' despite modules being enabled.
> — [so:39722565](https://stackoverflow.com/questions/39722565/lucene-module-in-orchard-cms-has-error) — stackoverflow, critical

### Elasticsearch rough edges

> Elasticsearch menu does not appear under Search submenu after activation. No option to select default search provider in search settings. `InvalidOperationException` when accessing `/search` page and content types menu due to unresolved `ElasticIndexSettingsService`.
> — [gh-discussion:orchardcms/OrchardCore#16423](https://github.com/orgs/OrchardCMS/discussions/16423) — github-discussion, critical

### Filtering limits

> Built-in Lucene search cannot filter out file links, apply taxonomy filters, or geographic/date filtering for Orchard CMS 1.10.1 site.
> — [so:61599759](https://stackoverflow.com/questions/61599759/using-azure-search-to-index-and-search-an-orchard-cms-site) — stackoverflow, critical

### Hosting-environment incompatibility

> `UnauthorizedAccessException` to Lucene.dll on Network Solutions Windows Hosting and cannot grant access rights due to shared hosting limitations.
> — [so:39360843](https://stackoverflow.com/questions/39360843/cannot-get-orchard-cms-site-to-load-on-network-solutions-windows-hosting) — stackoverflow, critical

## Feature requests

- Programmatic `AlterTypeDefinition` that appends to existing indexes rather than replacing
- External data source adapters (custom SQL, external API) into indexes
- First-class filtering: taxonomy, date, geographic
- Better diagnostic surface for "search returns nothing"

## Recurring failure shape

1. **Silent index failure** — rebuild reports success, search returns nothing, no exception surfaces.
2. **Schema-recipe tight coupling** — indexes configured through recipes are first-class; programmatic configuration is painful.
3. **Shared-hosting incompatibility** — Lucene.NET assembly access rights fail on restricted hosts.
4. **Elasticsearch integration still rough** — menu visibility, service registration order, settings provider wiring.

## Gaps

- Performance characteristics at large corpus size (>100k documents) not well represented.
- Azure Search integration is talked about but under-documented in this corpus.

## Query replay

```sql
SELECT source_id, source_url, platform, severity,
       CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score,
       module_mentioned, pain_points
FROM read_csv('research/customer/enriched/signals.csv', header=true, all_varchar=true)
WHERE pain_points <> ''
  AND (lower(pain_points) LIKE '%lucene%' OR lower(pain_points) LIKE '%elastic%'
    OR lower(pain_points) LIKE '%full-text%' OR lower(pain_points) LIKE '%search index%'
    OR lower(pain_points) LIKE '%indexing%')
ORDER BY CASE severity WHEN 'critical' THEN 4 WHEN 'significant' THEN 3 WHEN 'minor' THEN 2 ELSE 1 END DESC,
         score DESC LIMIT 50;
```
