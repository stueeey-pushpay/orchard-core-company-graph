---
description: Headless & GraphQL pain — GraphQL schema limits on non-ContentItem types, REST API auth friction, intermittent query failures, SignalR + JWT interop.
tags: [theme, headless, graphql, api, rest, jwt, signalr]
signal_source: ../enriched/signals.csv
captured: 2026-04-23
pain_sources: 285
---

# Headless & GraphQL

Orchard Core's GraphQL works for ContentItem-shaped reads. The pain appears when users step off that path: structuring a GraphQL schema over a custom SQL-backed type, filtering content by fields that don't have indexes, or authenticating programmatic API clients (JWT + external IdP + SignalR) against OC endpoints.

## Signal summary

| Metric | Value |
|---|---:|
| Pain sources | 285 |
| Critical | ~20 |
| Significant | ~90 |
| Top modules | GraphQL, Contents, OpenId |

## Verbatim evidence

### GraphQL schema limits

> Cannot properly structure schema for SQL query on custom non-ContentItem type in GraphQL. Cannot get the type of a property out in GraphQL schema definition.
> — [gh-discussion:orchardcms/OrchardCore#7404](https://github.com/orgs/OrchardCMS/discussions/7404) — github-discussion, significant

> Cannot group multiple related parts (table1, table2, table3) into a single structured object in GraphQL response.
> — [so:70697378](https://stackoverflow.com/questions/70697378/modifiy-response-from-graphql-orchard) — stackoverflow, significant

> Difficult to initiate GraphQL query from backend requiring tedious `HttpClient` setup for Excel export.
> — [gh-discussion:orchardcms/OrchardCore#12097](https://github.com/orgs/OrchardCMS/discussions/12097) — github-discussion, significant

### Intermittent / reliability

> GraphQL query returns unpredictable results with errors 1 out of 20 requests despite working 95% of the time.
> — [gh-discussion:orchardcms/OrchardCore#9237](https://github.com/orgs/OrchardCMS/discussions/9237) — github-discussion, critical

> Cannot fetch GraphQL API data from JavaScript on the same server despite successful Postman requests, browser console shows errors.
> — [gh-discussion:orchardcms/OrchardCore#15864](https://github.com/orgs/OrchardCMS/discussions/15864) — github-discussion, critical

> `ContentElement`'s `Elements` property with `_elements` dictionary is not thread-safe, potentially causing issues with parallel GraphQL operations or handlers.
> — [gh-discussion:orchardcms/OrchardCore#15107](https://github.com/orgs/OrchardCMS/discussions/15107) — github-discussion, critical

### Filtering / search within GraphQL

> Unable to implement full text search in Headless CMS via GraphQL. `api/lucene/content` returns no results. Lucene search at `/search?Terms=string` returns no results despite rebuilt indices.
> — [gh-discussion:orchardcms/OrchardCore#14698](https://github.com/orgs/OrchardCMS/discussions/14698) — github-discussion, significant

> Nuxt-Apollo query with filter on product description returns network error 'Server response was missing'. Cannot filter products by description using GraphQL query from Orchard Core.
> — [so:69739193](https://stackoverflow.com/questions/69739193/nuxt-apollo-network-error-server-response-was-missing-for-query-filtered-pro) — stackoverflow, critical

### REST API / auth

> API endpoint `https://localhost:44300/api/content/<content id>` returns 401 Unauthorized despite being logged in as administrator with API roles enabled. Swagger UI 'Try it out' functionality also returns 401 Unauthorized.
> — [gh-discussion:orchardcms/OrchardCore#11606](https://github.com/orgs/OrchardCMS/discussions/11606) — github-discussion, critical

> `[Authorize]` attribute on Web API does not work under Orchard CMS, returning 'Not found' page instead of authenticating.
> — [so:21864397](https://stackoverflow.com/questions/21864397/authorization-through-a-asp-net-web-api-in-orchard-cms) — stackoverflow, critical

### SignalR + JWT

> SignalR ChatHub with `[Authorize]` returns 401 error despite working JWT authentication on API endpoints. SignalR connection fails with Promise.catch error even without `Authorize` attribute.
> — [gh-discussion:orchardcms/OrchardCore#16887](https://github.com/orgs/OrchardCMS/discussions/16887) — github-discussion, critical

### Headless + frontend routing

> Same Orchard Core headless app shows initial configuration page when switching between Docker and Visual Studio using same database.
> — [gh-discussion:orchardcms/OrchardCore#15562](https://github.com/orgs/OrchardCMS/discussions/15562) — github-discussion, critical

> Unclear how to implement Orchard permissions system in headless UI for Blazor/React to authorize add/edit/delete buttons.
> — [gh-discussion:orchardcms/OrchardCore#11454](https://github.com/orgs/OrchardCMS/discussions/11454) — github-discussion, mixed

## Feature requests

- GraphQL schema builder for non-ContentItem types
- First-class full-text search exposed via GraphQL (referenced in multiple reports)
- Grouped / structured GraphQL responses across multiple parts
- API-first permission model usable by SPA clients (Blazor, React)
- Programmatic-client JWT issuance examples

## Recurring failure shape

1. **Schema lock-in to ContentItem** — if your data isn't shaped as ContentItems + parts, GraphQL doesn't help.
2. **Lucene-via-API** — rebuilt indexes, returns no results, no clear debugging path.
3. **Auth scenario matrix** — admin-logged-in API calls work; client-credentials/JWT/SignalR don't, each with a different failure mode.
4. **Thread-safety in hot paths** — at least one reported race in `ContentElement.Elements`.

## Gaps

- No data on GraphQL performance at scale.
- Private/enterprise headless deployments don't surface here.

## Query replay

```sql
SELECT source_id, source_url, platform, severity,
       CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score,
       module_mentioned, pain_points
FROM read_csv('research/customer/enriched/signals.csv', header=true, all_varchar=true)
WHERE pain_points <> ''
  AND (lower(pain_points) LIKE '%graphql%' OR lower(pain_points) LIKE '%headless%'
    OR lower(pain_points) LIKE '%rest api%' OR lower(pain_points) LIKE '%api endpoint%'
    OR lower(pain_points) LIKE '%json api%')
ORDER BY CASE severity WHEN 'critical' THEN 4 WHEN 'significant' THEN 3 WHEN 'minor' THEN 2 ELSE 1 END DESC,
         score DESC LIMIT 50;
```
