---
description: Deployment & ops pain — Azure App Service quirks, Docker with custom modules, IIS path/permissions, reverse-proxy/load-balancer configs. Operationalising OC is where a lot of projects stall.
tags: [theme, deployment, ops, azure, docker, iis, linux, load-balancer]
signal_source: ../enriched/signals.csv
captured: 2026-04-23
pain_sources: 300
---

# Deployment & ops

The framework runs. Getting it to run reliably in production — across Azure App Service, Docker, IIS, Linux + nginx, load balancers, read-only filesystems — is where a large share of pain lives. Most failure reports are *"works locally, breaks in environment X"*.

## Signal summary

| Metric | Value |
|---|---:|
| Pain sources | 300 |
| Critical | ~40 |
| Significant | ~140 |
| Top environments in text | Azure, Docker, IIS, nginx, WebMatrix (legacy) |

## Verbatim evidence

### Load balancer / reverse proxy

> No guidance available for deploying Orchard CMS behind a generic load balancer outside of Windows Azure. Media files and App_Data files like search indexes cause issues in web farm scenarios. Output and database caching use local memory without distributed invalidation. Session state stored in local memory problematic for load balanced setup.
> — [so:31084710](https://stackoverflow.com/questions/31084710/running-an-orchard-cms-site-behind-a-load-balancer) — stackoverflow, critical, score 7

> Hosting Orchard behind nginx reverse proxy at `http://domain.com/backend` redirects to `http://domain.com/Login.aspx` causing 404 error.
> — [gh-discussion:orchardcms/OrchardCore#12799](https://github.com/orgs/OrchardCMS/discussions/12799) — github-discussion, critical

### Azure specifics

> Deployment package does not include CMS settings, content, and widgets from development environment.
> — [so:6404330](https://stackoverflow.com/questions/6404330/how-to-deploy-an-orchard-cms-site-including-all-settings-and-content-from-devel) — stackoverflow, critical, score 30

> `ClickToBuildAzurePackage.cmd` fails consistently when building for Azure deployment. Publishing Orchard.Azure solution results in Autofac constructor binding error. Deploying Azure package requires folder permissions that cannot be set without remote desktop.
> — [so:6442141](https://stackoverflow.com/questions/6442141/how-to-deploy-orchard-cms-in-windows-azure) — stackoverflow, critical, score 6

> OC Media module tries to cache files locally in `App_Data` when `WEBSITE_RUN_FROM_PACKAGE=1` makes filesystem read-only. Site fails to startup due to inability to create directory in App_Data.
> — [gh-discussion:orchardcms/OrchardCore#14684](https://github.com/orgs/OrchardCMS/discussions/14684) — github-discussion, critical

> Email Messaging module enables successfully on Azure but user settings do not show email-dependent fields and emails are not sent. Custom module for sending emails works on dev server but fails on Azure with same SMTP settings.
> — [so:12009815](https://stackoverflow.com/questions/12009815/email-messaging-module-is-not-working-on-azure) — stackoverflow, critical, score 5

### Docker

> Custom module Razor page views work in IDE debugging but fail to load when deployed to Docker.
> — [gh-discussion:orchardcms/OrchardCore#8767](https://github.com/orgs/OrchardCMS/discussions/8767) — github-discussion, critical

> Cannot add custom module to running Orchard instance in Docker without rebuilding image; deployment feature does not work.
> — [gh-discussion:orchardcms/OrchardCore#9356](https://github.com/orgs/OrchardCMS/discussions/9356) — github-discussion, critical

> Orchard Core 2.0.2 API endpoints fail after few calls with inotify user limit error requiring Docker container recreation. Unclear how to set `reloadOnChanges` to false in `Program.cs` for Linux Docker container.
> — [gh-discussion:orchardcms/OrchardCore#17231](https://github.com/orgs/OrchardCMS/discussions/17231) — github-discussion, critical

### IIS / virtual directories / static files

> Virtual directory `/downloads` inside Orchard web app returns 404 error despite IIS configuration and `IgnoreRoute` addition.
> — [so:9369625](https://stackoverflow.com/questions/9369625/virtual-directory-inside-orchard-web-application) — stackoverflow, critical, score 7

> Static resources (CSS/JS) from `/Modules/` directory return 404 while Core static content loads fine after WebPI deployment to IIS7.
> — [so:13475608](https://stackoverflow.com/questions/13475608/orchard-cms-static-resources-from-modules-return-404) — stackoverflow, critical

> Admin theme fails on Windows IIS 10 with hidden left menu and unusable admin options, works fine locally.
> — [gh-discussion:orchardcms/OrchardCore#10272](https://github.com/orgs/OrchardCMS/discussions/10272) — github-discussion, critical

### Production-only failures

> `System.IdentityModel.Tokens.Jwt` namespace error occurs only in production Orchard CMS deployment despite working in development.
> — [so:48738977](https://stackoverflow.com/questions/48738977/jwt-does-not-exist-in-the-namespace-system-identitymodel-tokens-in-productio) — stackoverflow, critical

> Custom module cannot be enabled in Orchard 1.8 after deployment despite working locally with same database and no visible error logs.
> — [so:24176158](https://stackoverflow.com/questions/24176158/orchard-1-8-cant-enable-custom-module) — stackoverflow, critical

> Orchard 1.8 site works locally via WebMatrix but returns 404 error after deployment to server due to `SqlCe` driver access denied exception.
> — [so:23624832](https://stackoverflow.com/questions/23624832/orchard-1-8-getting-404-not-found-error-deployed-via-web-matrix) — stackoverflow, critical, score 5

### DotNest / managed hosting

> Deployment to DotNest results in broken site with wrong pages, content, layout, and missing images. Unclear steps for setting up Deployment plan; no default replication option. No safe rollback feature when deployment breaks production site.
> — [gh-discussion:orchardcms/OrchardCore#17329](https://github.com/orgs/OrchardCMS/discussions/17329) — github-discussion, critical

## Feature requests

- First-class distributed cache invalidation for load-balanced deployments
- Safe deploy-over-existing-tenant mode that doesn't touch App_Data
- Read-only-filesystem media pipeline (`WEBSITE_RUN_FROM_PACKAGE` support)
- Deployment rollback hooks
- nginx/Traefik reverse-proxy configuration recipe

## Recurring failure shape

1. **File system assumptions** — many features assume writable `App_Data`; cloud environments with ephemeral or read-only storage break.
2. **Caching scoped to single process** — output cache, database cache, shape table cache — none distributed by default.
3. **Module deployment is static** — no "upload a module to a running instance", must rebuild image/redeploy.
4. **"Works locally, broken in production"** — most often Razor compilation, static file routing, or SMTP config differences.

## Gaps

- Specific .NET versions / Linux distros are often absent from reports — reconstruction requires opening the raw source.
- Kubernetes/cloud-native deployment experience is thin in this corpus — most deployments are single-instance or Azure App Service.

## Query replay

```sql
SELECT source_id, source_url, platform, severity,
       CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score,
       module_mentioned, pain_points
FROM read_csv('research/customer/enriched/signals.csv', header=true, all_varchar=true)
WHERE pain_points <> ''
  AND (lower(pain_points) LIKE '%deploy%' OR lower(pain_points) LIKE '%docker%'
    OR lower(pain_points) LIKE '%azure%' OR lower(pain_points) LIKE '%linux%'
    OR lower(pain_points) LIKE '%iis%' OR lower(pain_points) LIKE '%nginx%'
    OR lower(pain_points) LIKE '%load balancer%')
ORDER BY CASE severity WHEN 'critical' THEN 4 WHEN 'significant' THEN 3 WHEN 'minor' THEN 2 ELSE 1 END DESC,
         score DESC LIMIT 50;
```
