---
description: Documentation gaps + learning curve — tutorials that no longer compile, missing examples for non-trivial scenarios, "magic" in the abstractions. Closest signal to "why people bounce off".
tags: [theme, documentation, tutorials, learning-curve, magic, abstractions]
signal_source: ../enriched/signals.csv
captured: 2026-04-23
pain_sources: 202
---

# Documentation & learning curve

The most-cited phrase across public discussion is *steep learning curve*. The framework's power — multi-tenancy, composition via features, content-as-documents, three-layer rendering — lands on new users as "magic" and "indirection". Documentation gaps amplify this: tutorials that compile errors at runtime, missing end-to-end samples for common flows (OC-as-auth-server, headless, Docker deploy with modules, content export/import), and TinyMCE/jQuery/third-party docs that lag version bumps.

## Signal summary

| Metric | Value |
|---|---:|
| Pain sources (docs + learning curve) | 202 |
| Critical | ~18 |
| Significant | ~60 |
| Top platforms | stackoverflow (~120), github-discussion (~60), reddit (~15) |

## Verbatim evidence

### Tutorials that don't compile

> Getting started documentation has compile errors like `Orchard does not contain GetContentItemByIdAsync`. `MarkdownToHtmlAsync` method does not compile in tutorial.
> — [gh-discussion:orchardcms/OrchardCore#17991](https://github.com/orgs/OrchardCMS/discussions/17991) — github-discussion, critical

> `RuntimeBinderException` occurs when accessing `/admin` after activating module following admin menu tutorial.
> — [gh-discussion:orchardcms/OrchardCore#14628](https://github.com/orgs/OrchardCMS/discussions/14628) — github-discussion, critical

> Internal Server Error occurs intermittently when running new Orchard Core CMS app after following official documentation.
> — [gh-discussion:orchardcms/OrchardCore#9946](https://github.com/orgs/OrchardCMS/discussions/9946) — github-discussion, critical

> Calendar does not display on screen after completing 18 tutorials for Orchard CMS 1.6. No queries appear in dropdown when editing template in tutorial 13, causing error when creating calendar widget.
> — [so:18345558](https://stackoverflow.com/questions/18345558/completed-an-orchard-tutorial-on-displaying-a-calendar-but-nothing-displays) — stackoverflow, critical

> Newly created module following tutorial does not appear in modules list despite correct placement and implementation.
> — [so:18683276](https://stackoverflow.com/questions/18683276/orchard-module-new-appeared-in-the-list) — stackoverflow, critical

### Missing docs for advanced scenarios

> No documentation on configuring OrchardCore CMS as OpenId Authorization Server to issue JWT tokens. Unclear how to configure resource server to validate tokens issued by OrchardCore CMS.
> — [gh-discussion:orchardcms/OrchardCore#6984](https://github.com/orgs/OrchardCMS/discussions/6984) — github-discussion, critical, score 9

> No documentation found for upgrading TinyMCE in Orchard CMS. TinyMCE 4.1.6 in Orchard CMS 1.9.1 has security vulnerabilities. Unclear if TinyMCE 7 is compatible with Orchard CMS 1.9.1.
> — [gh-discussion:orchardcms/OrchardCore#16476](https://github.com/orgs/OrchardCMS/discussions/16476) — github-discussion, critical

> Unclear documentation on configuration section naming (`OrchardCore_Shells_Database` vs `OrchardCore.Shells.Database`).
> — [gh-discussion:orchardcms/OrchardCore#10414](https://github.com/orgs/OrchardCMS/discussions/10414) — github-discussion, critical

> Existing documentation for Oracle 11g integration is outdated and does not work with Orchard 1.10.
> — [so:41022117](https://stackoverflow.com/questions/41022117/how-to-use-oracle-to-orchard-1-10) — stackoverflow, critical

### The "magic" / abstraction complaint

> steep learning curve | architecture seems to have too much indirections and abstractions | use of dynamic in some places | overall, a bit too much magic for my taste, as I prefer things to be more explicit
> — [reddit:t3_1qngnxc](https://www.reddit.com/r/dotnet/comments/1qngnxc/net_cms_open_source_projects_in_2026/) — reddit, mixed sentiment, score 61

> Learning Orchard has a steep curve, especially when customizing and developing modules. Module development has a learning curve almost as steep as Eve Online.
> — [reddit:t3_2u9foe](https://www.reddit.com/r/orchardcms/comments/2u9foe/orchard_thoughts_after_first_build/) — reddit, mixed sentiment

> Unclear when to create custom Content Fields versus Content Parts. Unclear how to implement customizable regex validation from admin panel.
> — [gh-discussion:orchardcms/OrchardCore#15417](https://github.com/orgs/OrchardCMS/discussions/15417) — github-discussion, mixed

### Setup / recovery docs missing

> Standard admin password reset method from documentation fails to work in Orchard 1.8 with WebMatrix.
> — [so:23753989](https://stackoverflow.com/questions/23753989/retrieve-admin-password-on-orchard-1-8) — stackoverflow, critical, score 5

> Exception `Shape type UserMenu not found` prevents access to admin dashboard despite following documentation and tutorials.
> — [gh-discussion:orchardcms/OrchardCore#9603](https://github.com/orgs/OrchardCMS/discussions/9603) — github-discussion, critical

### Orchard vs Orchard Core confusion

> Confused about difference between Orchard Core and Orchard CMS; IT dept using Orchard CMS lacks design module and proper templating.
> — [gh-discussion:orchardcms/OrchardCore#10299](https://github.com/orgs/OrchardCMS/discussions/10299) — github-discussion, negative

## Feature requests

- End-to-end tutorials for the common "hard" flows: headless, OC-as-auth-server, Docker + modules, recipes-as-source-of-truth, cross-tenant SSO
- Up-front "Orchard 1.x vs Orchard Core" disambiguation on every landing page
- Version-stamped tutorials — each lists the OC/.NET version it was validated against

## Recurring failure shape

1. **Docs drift silently** — tutorials continue to exist after the framework moves past them; users find them via search, run them, get a broken experience.
2. **Happy path only** — framework docs cover the obvious path; the second-step non-obvious scenarios (auth-server, distributed caching, custom drivers) are either missing or require combining unlinked fragments.
3. **Terminology blurs** — *Orchard*, *Orchard CMS*, *Orchard Core*, *OC*, `Orchard.*` namespaces vs `OrchardCore.*` — users land on wrong docs constantly.
4. **The "magic" critique is cultural, not technical** — users from more explicit ecosystems (recent .NET Core MVC, minimal APIs) read composition and DI-driven discovery as indirection. This doesn't get fixed by docs alone.

## Gaps

- No data on *how many* visitors bounce off without posting. Corpus captures the ones who tried and asked.
- Non-English users underrepresented; may be failing quietly.

## Query replay

```sql
SELECT source_id, source_url, platform, severity,
       CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score,
       module_mentioned, pain_points
FROM read_csv('research/customer/enriched/signals.csv', header=true, all_varchar=true)
WHERE pain_points <> ''
  AND (lower(pain_points) LIKE '%documentation%' OR lower(pain_points) LIKE '%docs%'
    OR lower(pain_points) LIKE '%tutorial%' OR lower(pain_points) LIKE '%examples%'
    OR lower(pain_points) LIKE '%steep%' OR lower(pain_points) LIKE '%learning curve%'
    OR lower(pain_points) LIKE '%magic%')
ORDER BY CASE severity WHEN 'critical' THEN 4 WHEN 'significant' THEN 3 WHEN 'minor' THEN 2 ELSE 1 END DESC,
         score DESC LIMIT 50;
```
