---
description: Media & assets pain — storage backend bugs (S3, Azure Blob), placement in content types, cache folder publicly accessible, read-only-filesystem incompatibility.
tags: [theme, media, assets, s3, azure-blob, image-processing]
signal_source: ../enriched/signals.csv
captured: 2026-04-23
pain_sources: 381
---

# Media & assets

Media storage pluggability is designed for it; pain appears at the integration seams — S3 adapter gaps, Azure Blob + DataProtection conflicts, `MediaField` placement rules silently failing, resized-image cache leaking publicly. And the read-only-filesystem footgun: OC caches media locally even when `App_Data` is not writable.

## Signal summary

| Metric | Value |
|---|---:|
| Pain sources | 381 |
| Critical | ~20 |
| Significant | ~130 |
| Top modules | Media, MediaLibrary, Orchard.Media (1.x) |

## Verbatim evidence

### Storage backend gaps

> S3 Storage provider for Orchard 1.7 media is out of date and incomplete. Images upload to S3 but don't display when clicking folders. Missing implementations for create file, rename folder, get file, and get storage path methods. Thumbnails not working because media manager's Open/Get methods don't work with S3.
> — [so:17879851](https://stackoverflow.com/questions/17879851/orchard-cms-1-7-media-with-s3-storage) — stackoverflow, critical, score 2

> OC Media module tries to cache files locally in `App_Data` when `WEBSITE_RUN_FROM_PACKAGE=1` makes filesystem read-only. Site fails to startup due to inability to create directory in App_Data.
> — [gh-discussion:orchardcms/OrchardCore#14684](https://github.com/orgs/OrchardCMS/discussions/14684) — github-discussion, critical

### Public cache-folder exposure

> Resized and cached images in `(is|ms|sm)-cache` folders are publicly accessible despite `AuthorizationHandler` permissions for secure media access.
> — [gh-discussion:orchardcms/OrchardCore#10375](https://github.com/orgs/OrchardCMS/discussions/10375) — github-discussion, critical

### Placement doesn't bind

> Placement ContentPart rule for `MediaField` in `BackgroundPart` does not work, resulting in `Model.Background` being null.
> — [gh-discussion:orchardcms/OrchardCore#18149](https://github.com/orgs/OrchardCMS/discussions/18149) — github-discussion, critical

### MediaLibrary stability on toggle

> `Shape type ResizeMediaUrl not found` exception occurs when accessing projection with MediaLibrary enabled. MediaLibrary component stops working after being disabled/enabled multiple times and site relocation.
> — [so:20250562](https://stackoverflow.com/questions/20250562/orchard-shape-type-resizemediaurl-not-found-exception-medialibrary-component-no) — stackoverflow, critical

### Permissions & access

> Cannot create media folders due to `UnauthorizedAccessException` when inserting pictures in Orchard admin.
> — [so:13740922](https://stackoverflow.com/questions/13740922/orchard-cannot-access-to-media-file-access-is-denied) — stackoverflow, critical

> Restored Media/Default directory results in 404 errors for all Media folder resources.
> — [so:27162169](https://stackoverflow.com/questions/27162169/http-404-the-media-directory-is-not-serving-images) — stackoverflow, critical

### Module-dependency confusion

> ImageGallery and PrettyGallery modules fail to enable due to missing `Orchard.Media` dependency despite the DLL being present in multiple locations.
> — [so:18262609](https://stackoverflow.com/questions/18262609/orchard-imagegallery-module-missing-orchard-media) — stackoverflow, critical

### Deploy/publish interactions

> Visual Studio Web Publish fails with error about missing web.config in Media folder despite file existing.
> — [so:14652988](https://stackoverflow.com/questions/14652988/why-cant-web-publish-deploy-find-my-web-config) — stackoverflow, critical, score 6

## Feature requests

- Completed / modernised S3 storage provider
- Read-only-filesystem compatible media pipeline (defer cache to external blob store)
- Authorisation applied to `(is|ms|sm)-cache` resized-image folders
- Clearer `MediaField` placement + bind path diagnostics

## Recurring failure shape

1. **Storage backends are plugins, not peers** — the non-disk backends (S3, Azure Blob) are incomplete relative to local disk.
2. **Resized-image caching leaks security boundaries** — secure media becomes publicly cached at resize-time.
3. **Placement rules for MediaField silently fail** — no diagnostic when the binding doesn't resolve.
4. **Read-only-filesystem assumption broken** — OC assumes writable `App_Data`.

## Gaps

- No data on media volume / performance at scale.
- CDN-fronted media setups not discussed in this corpus.

## Query replay

```sql
SELECT source_id, source_url, platform, severity,
       CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score,
       module_mentioned, pain_points
FROM read_csv('research/customer/enriched/signals.csv', header=true, all_varchar=true)
WHERE pain_points <> ''
  AND (lower(pain_points) LIKE '%media%' OR lower(pain_points) LIKE '%image%'
    OR lower(pain_points) LIKE '%upload%' OR lower(pain_points) LIKE '%asset%')
ORDER BY CASE severity WHEN 'critical' THEN 4 WHEN 'significant' THEN 3 WHEN 'minor' THEN 2 ELSE 1 END DESC,
         score DESC LIMIT 50;
```
