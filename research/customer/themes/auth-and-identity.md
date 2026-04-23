---
description: Auth & identity pain — OpenId/OpenIddict, OAuth, JWT, login flows, external identity providers. Token issuance, cross-microservice validation, cross-tenant auth dominate.
tags: [theme, auth, identity, openid, openiddict, oauth, jwt, sso]
signal_source: ../enriched/signals.csv
captured: 2026-04-23
pain_sources: 338
---

# Auth & identity

Orchard Core can be an OpenID authorization server, a resource server, a federated client, or all three — and the documentation, by user report, does not clearly separate those modes. The pain concentrates on *token issuance/validation across boundaries* (multi-tenant, multi-microservice, external IdP), rather than on single-tenant sign-in.

## Signal summary

| Metric | Value |
|---|---:|
| Pain sources | 338 |
| Critical | ~20 |
| Significant | ~110 |
| Top modules | OpenId, OpenIddict, Users, Multi-tenancy |
| Platforms | stackoverflow (~170), github-discussion (~130), github-issue (~30) |

## Verbatim evidence

### OpenId as authorization server — docs gap

> No documentation on configuring OrchardCore CMS as OpenId Authorization Server to issue JWT tokens. Unclear how to configure resource server to validate tokens issued by OrchardCore CMS. `JwtBearer` configuration with OrchardCore as authority does not work.
> — [gh-discussion:orchardcms/OrchardCore#6984](https://github.com/orgs/OrchardCMS/discussions/6984) — github-discussion, critical, score 9

> Books microservice cannot validate authentication tokens issued by SSO microservice using OpenIddict.
> — [gh-discussion:orchardcms/OrchardCore#16534](https://github.com/orgs/OrchardCMS/discussions/16534) — github-discussion, critical

### Settings overwritten on migration

> `OpenIdServerSettings` are overwritten during CMS data migrations or upgrades, making tenants unusable until manually resaved in admin.
> — [gh-discussion:orchardcms/OrchardCore#11256](https://github.com/orgs/OrchardCMS/discussions/11256) — github-discussion, critical

### External provider / Azure AD

> Exception `Value cannot be null or empty. (Parameter 'areaName')` occurs when accessing `/Module2/hello` after configuring Azure AD authentication in `OrchardCore.Samples`.
> — [gh-discussion:orchardcms/OrchardCore#10033](https://github.com/orgs/OrchardCMS/discussions/10033) — github-discussion, critical

> Script to generate username for Azure AD login is completely ignored despite enabling 'use script for username' setting and adding log entries.
> — [gh-discussion:orchardcms/OrchardCore#13365](https://github.com/orgs/OrchardCMS/discussions/13365) — github-discussion, critical

> OpenId connect authorization fails with `unauthorized_client` and `client application not found` errors despite correct `client_id` configuration.
> — [gh-discussion:orchardcms/OrchardCore#9175](https://github.com/orgs/OrchardCMS/discussions/9175) — github-discussion, critical

> External PKCE OIDC authentication fails because `ExternalLoginCallback` overrides custom callback and ignores PKCE code verifier from session.
> — [gh-discussion:orchardcms/OrchardCore#8983](https://github.com/orgs/OrchardCMS/discussions/8983) — github-discussion, critical

### Cross-tenant identity

> No secure mechanism like `TempData` to pass authentication data between tenants without URL disclosure.
> — [gh-discussion:orchardcms/OrchardCore#10491](https://github.com/orgs/OrchardCMS/discussions/10491) — github-discussion, critical

### Session / cookie instability

> Users lose their Orchard cookie within 5–20 minutes after login on Orchard Core 1.8 with load balancer.
> — [gh-discussion:orchardcms/OrchardCore#18265](https://github.com/orgs/OrchardCMS/discussions/18265) — github-discussion, critical

> Wrong user displayed on frontend after login/logout while admin shows correct user. User session persists incorrectly across different users and browsers for 5–10 minutes.
> — [gh-discussion:orchardcms/OrchardCore#11911](https://github.com/orgs/OrchardCMS/discussions/11911) — github-discussion, critical

### Legacy Orchard 1.x patterns that still trip people

> `[Authorize]` attribute on Web API does not work under Orchard CMS, returning 'Not found' page instead of authenticating.
> — [so:21864397](https://stackoverflow.com/questions/21864397/authorization-through-a-asp-net-web-api-in-orchard-cms) — stackoverflow, critical, score 3

> `WorkContext.CurrentUser` always returns null despite user being authenticated and other user-related features working.
> — [so:27584286](https://stackoverflow.com/questions/27584286/why-is-workcontext-currentuser-always-null) — stackoverflow, critical, score 3

### Admin lockout

> Cannot access admin panel after accidentally configuring OpenID to only use external login which is not fully working.
> — [gh-discussion:orchardcms/OrchardCore#16610](https://github.com/orgs/OrchardCMS/discussions/16610) — github-discussion, critical

> New page on Orchard 1.8 site prompts for login credentials despite site being totally public.
> — [gh-discussion:orchardcms/OrchardCore#17399](https://github.com/orgs/OrchardCMS/discussions/17399) — github-discussion, critical

### Data-protection interaction

> User information appears empty during OpenId authorization after deleting data protection folders.
> — [gh-discussion:orchardcms/OrchardCore#13945](https://github.com/orgs/OrchardCMS/discussions/13945) — github-discussion, critical

## Feature requests

- End-to-end examples of OC-as-auth-server for microservices (referenced repeatedly)
- First-class cross-tenant single-sign-on with recipe support
- Safer defaults for admin-lockout recovery (today, breaks require file-system intervention)

## Recurring failure shape

1. **Role confusion** — users don't cleanly separate "OC issues tokens" from "OC validates tokens" from "OC delegates to external IdP". The UI and docs conflate modes.
2. **Settings that don't survive upgrades** — `OpenIdServerSettings` specifically.
3. **External IdP customization escape hatches** are limited — PKCE + username scripts + callback overrides all show "hook is ignored" patterns.
4. **Cookie/session instability at the edge** — load balancers, reverse proxies, multi-instance.

## Gaps

- No breakdown by `.NET` version or OC version in the signal text — many cookie/session reports could be configuration, not framework.
- Private IdPs (Okta, Auth0) underrepresented vs Azure AD.

## Query replay

```sql
SELECT source_id, source_url, platform, severity,
       CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score,
       module_mentioned, pain_points
FROM read_csv('research/customer/enriched/signals.csv', header=true, all_varchar=true)
WHERE pain_points <> ''
  AND (lower(pain_points) LIKE '%openid%' OR lower(pain_points) LIKE '%authent%'
    OR lower(pain_points) LIKE '%login%' OR lower(pain_points) LIKE '%oauth%'
    OR lower(pain_points) LIKE '%jwt%' OR lower(pain_points) LIKE '%saml%')
ORDER BY CASE severity WHEN 'critical' THEN 4 WHEN 'significant' THEN 3 WHEN 'minor' THEN 2 ELSE 1 END DESC,
         score DESC
LIMIT 50;
```
