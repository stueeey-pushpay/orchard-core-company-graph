---
description: Who Orchard Core is compared to — Umbraco (top-of-mind rival), WordPress (as incumbent to migrate from/to), DotNest (ecosystem host), DotNetNuke/Sitecore/Drupal (drop-in comparisons).
tags: [theme, competitive, comparison, umbraco, wordpress, dotnest, dotnetnuke]
signal_source: ../enriched/signals.csv
captured: 2026-04-23
mentions: 225
---

# Competitive landscape

When users name alternatives, four patterns emerge: **Umbraco** (the most-mentioned peer, usually in "X vs Y" evaluations), **WordPress** (incumbent users migrating to or from), **DotNest** (the managed hosting service — mentioned positively, all from OC's own community), and the legacy .NET CMS cluster — **DotNetNuke**, **Sitecore**, **Drupal** — mostly as "we're moving off".

## Signal summary

| Competitor | Mentions | Negative | Mixed | Positive |
|---|---:|---:|---:|---:|
| Umbraco | 16 | 5 | 11 | 0 |
| WordPress / Wordpress | 18 | 9 | 5 | 4 |
| DotNest | 8 | 1 | 1 | 6 |
| Orchard (legacy 1.x) | 7 | 2 | 4 | 1 |
| DotNetNuke | 4 | 1 | 2 | 1 |
| Drupal | 3 | 2 | 0 | 1 |
| Blazor (competing rendering model) | 4 | 2 | 2 | 0 |
| Strapi | 2 | 0 | 2 | 0 |
| Sitecore | 1 | 1 | 0 | 0 |

Sentiment is attached to the post containing the mention — it reflects how the post itself reads about Orchard Core, not about the competitor. A negative-sentiment post that mentions Umbraco is a user frustrated with OC who is considering Umbraco.

## Verbatim evidence

### Umbraco — the direct peer

> steep learning curve | architecture seems to have too much indirections and abstractions | use of dynamic in some places | overall, a bit too much magic for my taste, as I prefer things to be more explicit
> — [reddit:t3_1qngnxc](https://www.reddit.com/r/dotnet/comments/1qngnxc/net_cms_open_source_projects_in_2026/) — reddit, mixed (Umbraco named as alternative being considered)

> Current Umbraco 4.03 multi-tenancy setup is hacky with shared skin issues. Hosting limitations require single CMS installation with proper multi-tenancy support.
> — [so:5677694](https://stackoverflow.com/questions/5677694/multi-tenancy-support-umbraco-vs-orchard-project) — stackoverflow, negative (user moving FROM Umbraco TO OC specifically for multi-tenancy)

> Learning Orchard has a steep curve, especially when customizing and developing modules. Module development has a learning curve almost as steep as Eve Online.
> — [reddit:t3_2u9foe](https://www.reddit.com/r/orchardcms/comments/2u9foe/orchard_thoughts_after_first_build/) — reddit, mixed

> Uncertain if Umbraco supports MVC views properly beyond just Razor syntax support. Limited documentation on Umbraco's new Razor syntax makes it concerning.
> — [so:5565086](https://stackoverflow.com/questions/5565086/is-orchard-or-umbraco-mvc) — stackoverflow, mixed

> Current UI lacks hierarchy for content storage and uses full page postbacks when saving content.
> — [gh-discussion:orchardcms/OrchardCore#10965](https://github.com/orgs/OrchardCMS/discussions/10965) — github-discussion, mixed

> Orchard CMS import tool too slow for 50k page website, taking hours and causing performance issues with larger batches.
> — [so:5048738](https://stackoverflow.com/questions/5048738/choosing-a-cms-episerver-vs-orchard-vs-sitecore-vs-umbraco) — stackoverflow, negative

### WordPress — migration in both directions

> No available migration tools to move data from Orchard CMS to WordPress.
> — [so:67298300](https://stackoverflow.com/questions/67298300/migrating-from-orchard-cms-to-wordpress-cms) — stackoverflow, negative (user leaving OC)

> `CustomErrors` configuration in `web.config` is ignored in Orchard 1.7.2, preventing 404 redirect plugin from working. Old WordPress URLs show 404 pages without proper redirect handling after migration.
> — [so:22046119](https://stackoverflow.com/questions/22046119/404-redirect-in-orchard-1-7-2) — stackoverflow, negative (user migrated FROM WordPress, URLs broken)

> Cannot understand how to create page structure and content in OrchardCore CMS. No sufficient possibilities for managing site content or creating simple pages with rows/columns. Missing WYSIWYG editor and layout capabilities.
> — [gh-discussion:orchardcms/OrchardCore#11877](https://github.com/orgs/OrchardCMS/discussions/11877) — github-discussion, negative (user expects WordPress-grade editor)

> Allow users to use their Facebook or Google accounts to create accounts and log in, similar to the functionality in WordPress.
> — [reddit:t3_69t7ve](https://www.reddit.com/r/orchardcms/comments/69t7ve/allow_users_to_use_their_facebook_or_google/) — reddit, mixed (feature gap vs WordPress)

> Looks great! I think I saw your post on twitter (or something on the Orchard feed) when you launched it, good job.
> — [reddit:t1_c35etve](https://www.reddit.com/r/orchardcms/comments/mmnj9/just_migrated_from_wordpress_to_orchard_designed/c35etve/) — reddit, positive (user successfully migrated FROM WordPress TO OC)

### DotNest — ecosystem-community positive signal

> Microsoft's Azure cloud is one of the best ways to host an Orchard Core app (DotNest being the best, of course), it also has first-class support built right into Orchard.
> — [gh-discussion:orchardcms/OrchardCore#14185](https://github.com/orgs/OrchardCMS/discussions/14185) — github-discussion, positive

> We just migrated Show Orchard, the gallery of exemplary Orchard Core and Orchard 1.x sites from Orchard 1 to Orchard Core, still running on DotNest.
> — [gh-discussion:orchardcms/OrchardCore#14525](https://github.com/orgs/OrchardCMS/discussions/14525) — github-discussion, positive

> Deployment to DotNest results in broken site with wrong pages, content, layout, and missing images. Unclear steps for setting up Deployment plan; no default replication option. No safe rollback feature when deployment breaks production site.
> — [gh-discussion:orchardcms/OrchardCore#17329](https://github.com/orgs/OrchardCMS/discussions/17329) — github-discussion, negative (the one critical DotNest report)

### DotNetNuke — legacy .NET CMS migrations

> No tools or information found for migrating users from DotNetNuke to Orchard CMS, especially handling hashed passwords.
> — [so:23894314](https://stackoverflow.com/questions/23894314/migrating-users-from-dotnetnuke-to-orchard-cms) — stackoverflow, negative

> Uncertain about viable migration path from Orchard ASP.NET MVC to Orchard Core .NET Core MVC. Concerned that Orchard ASP.NET MVC activity is waning while Orchard Core is not yet stable.
> — [so:52045855](https://stackoverflow.com/questions/52045855/orchard-cms-asp-net-mvc-to-core-mvc) — stackoverflow, mixed (DotNetNuke mentioned as peer)

### Blazor — not a competitor but a rendering-model tension

> Blazor catch-all routing (`@page "/{*Slug}"`) takes priority over MVC `/admin` routes in OrchardCore decoupled CMS setup.
> — [gh-discussion:orchardcms/OrchardCore#15781](https://github.com/orgs/OrchardCMS/discussions/15781) — github-discussion, negative

> `UseBlazor` middleware handles all requests and blocks access to admin or tenant routes.
> — [gh-discussion:orchardcms/OrchardCore#15877](https://github.com/orgs/OrchardCMS/discussions/15877) — github-discussion, negative

> Unclear how to implement Orchard permissions system in headless UI for Blazor/React to authorize add/edit/delete buttons.
> — [gh-discussion:orchardcms/OrchardCore#11454](https://github.com/orgs/OrchardCMS/discussions/11454) — github-discussion, mixed

### Strapi — cross-stack auth comparison

> Unclear how to configure Orchard Core OpenID Connect scopes/tenants to generate JWTs for accessing non-Orchard resource servers like Strapi.
> — [so:62942397](https://stackoverflow.com/questions/62942397/how-do-i-get-orchard-core-to-generate-a-jwt-to-access-a-strapi-resource-server) — stackoverflow, mixed

## What users say they wish OC had (from competitors)

From [`../enriched/signals.csv`](../enriched/signals.csv) feature_requests that name a competitor:

- **Gutenberg-style block editor** (WordPress) — layout/row-column content editing, WYSIWYG parity
- **Social login out-of-the-box** (WordPress plugins) — Facebook/Google accounts with zero config
- **Drag-and-drop editor** (CraftCMS) — referenced directly in [#6882](https://github.com/orgs/OrchardCMS/discussions/6882)
- **Headless-first SaaS ergonomics** (Strapi, Sanity) — non-ContentItem GraphQL schemas, programmatic client JWT, SDK-per-framework

## Recurring evaluation narrative

Across reddit/SO evaluations, the shape is consistent:

1. User wants a .NET CMS (vs PHP/JS alternatives).
2. Compares Umbraco vs Orchard Core.
3. Umbraco named as "more straightforward", Orchard Core named as "more powerful but steep".
4. Tiebreaker: multi-tenancy (→ OC) or content-editor UX (→ Umbraco).

## Gaps

- No data on win/loss outcomes — we see the evaluation post, not what they chose.
- Enterprise-scale competitors (Sitecore, Optimizely) underrepresented — those conversations don't happen on Stack Overflow.
- No comparison data against headless SaaS (Contentful, Sanity, Hygraph) despite those being a major threat vector for `.NET CMS` share.

## Query replay

```sql
WITH exp AS (
  SELECT trim(c) AS competitor, sentiment, platform, source_id, source_url,
         substr(coalesce(nullif(pain_points,''), coalesce(nullif(feature_requests,''), quote_excerpt)), 1, 220) AS snippet
  FROM read_csv('research/customer/enriched/signals.csv', header=true, all_varchar=true),
       unnest(string_split(competitors, ' | ')) AS t(c)
  WHERE competitors <> '' AND trim(c) <> ''
)
SELECT competitor, COUNT(*) mentions,
       COUNT(*) FILTER (WHERE sentiment='negative') neg,
       COUNT(*) FILTER (WHERE sentiment='mixed') mix,
       COUNT(*) FILTER (WHERE sentiment='positive') pos
FROM exp GROUP BY competitor ORDER BY mentions DESC;
```
