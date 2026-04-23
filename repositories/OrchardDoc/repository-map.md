---
description: Annotated map of OrchardDoc — where concept articles, walkthroughs, release notes, and attachments live, and which articles are most useful as Orchard Core heritage context
tags: [repository-map, orcharddoc, heritage, reference]
source:
  repo: OrchardCMS/OrchardDoc
  commit: 1452f0ac91bad95f13e2f06491cca0fddd89577f
---

# OrchardDoc — repository map

Annotated tour of the Orchard 1.x documentation archive. Content is mostly in `docs/Documentation/` (~180 articles) and `docs/Walkthroughs/`; everything else is site-layout assets.

For what translates to Orchard Core and what doesn't, read the [gestalt](./gestalt.md).

---

## Annotated tree

```
OrchardDoc/
├── README.md                         ← single-line "how to contribute" pointer
├── docs/
│   ├── Documentation/                ← ~180 markdown articles (main content)
│   ├── Walkthroughs/                 ← tutorial sequences with screenshots
│   │   ├── AdminDesign/              ← 1.x admin redesign assets
│   │   ├── branding/                 ← Orchard brand assets (logos, SVGs)
│   │   └── conceptual/               ← conceptual walkthrough graphics
│   ├── Attachments/                  ← per-article screenshots and sample .zip files
│   └── Upload/                       ← older screenshot sets (pre-Attachments)
├── images/                           ← repo-level images
├── material/ rtd/ theme/             ← MkDocs-era site theming (not content)
└── .gitignore / mkdocs.yml
```

The theming folders (`material/`, `rtd/`, `theme/`) are static-site generator assets for rendering the docs site and contain no content of their own. The `Attachments/` and `Upload/` folders are the per-article asset libraries — images, sample zips, the occasional XML.

---

## The 180 articles, grouped

Orchard 1.x shipped its documentation as flat-file markdown in a single directory. The articles fall into six rough groups — there's no on-disk organisation by group.

### Concept / architecture — what 1.x concepts mean

Most useful for OC readers tracing vocabulary genealogy. These describe **why the primitive exists** in language often clearer than current OC docs:

- `How-Orchard-works.markdown` — the top-level architecture overview (booting, DI, content type system, request lifecycle, event bus, caching, etc.)
- `Basic-Orchard-Concepts.markdown` — glossary-style concept map (Content Item, Content type, Content Part, Content Field, Module, Feature, Manifest, Theme, Layout, Template, Shape, Placement, Zone, Widget, Layer)
- `Understanding-placement-info.markdown` — the original placement-rules deep-dive (XML-era, but the rules semantics carry over)
- `Understanding-content-handlers.markdown` — handler pattern origins
- `Understanding-data-access.markdown` — ⚠️ obsolete mechanism (NHibernate records); read for concept only
- `Understanding-permissions.markdown` — permission declaration pattern
- `Alternates.markdown` — the alternate-template selection mechanism
- `Anatomy-of-a-theme.markdown` — theme structure mental model
- `Templates.markdown` / `Template-file-syntax-guide.markdown` / `Template-files-and-their-locations.markdown` — template resolution rules (Razor-era)
- `Accessing-and-rendering-shapes.markdown` — shape API basics

### Walkthroughs — tutorial-shape

Hands-on sequences. Valuable for intent, not for direct code copy — 1.x APIs and project structure differ:

- `Getting-Started-with-Modules-Part-1/2/3/4.markdown` — the canonical four-part module tutorial
- `Walkthrough-Writing-An-Orchard-Module.markdown`
- `Building-a-hello-world-module.markdown`
- `Writing-a-content-part.markdown`
- `Writing-a-new-theme.markdown`
- `Writing-a-widget.markdown`
- `Creating-custom-content-types.markdown`
- `Creating-a-custom-field-type.markdown`
- `Creating-a-module-with-a-simple-text-editor.markdown`
- `Creating-1-n-and-n-n-relations.markdown`
- `Creating-Custom-Forms.markdown` / `Creating-Dynamic-Forms.markdown`
- `Creating-lists.markdown`
- `Creating-an-image-gallery.markdown`
- `Add-Custom-Settings-to-your-Theme.markdown`
- `Adding-a-Blog-to-Your-Site.markdown`
- `Customizing-the-default-theme.markdown`

### Administrative — using the Orchard 1.x admin

Era-specific (the admin has been redesigned in OC), but the conceptual operations (enable a feature, manage users, set up media, configure settings) carry over:

- `Getting-Started.markdown`, `First-steps-into-Orchard.markdown`
- `Installing-Orchard.markdown`, `Manually-installing-Orchard-zip-file.markdown`, `Installing-Orchard-Using-Web-PI.markdown`
- `Setup.markdown`
- `Getting-around-the-dashboard.markdown`
- `Enabling-and-disabling-features.markdown`
- `Managing-users-and-roles.markdown`, `Users.markdown`
- `Modifying-site-settings.markdown`
- `Media-management.markdown`, `Adding-and-managing-media-content.markdown`
- `Pages.markdown`, `Pages-editing.markdown`, `Pages-publishing.markdown`, `Adding-Pages-to-Your-Site.markdown`
- `Blogs.markdown`, `Comments.markdown`, `Moderating-comments.markdown`, `Organizing-content-with-tags.markdown`, `Tags.markdown`
- `Navigation.markdown`, `Navigation-and-menus.markdown`, `Managing-widgets.markdown`
- `Search-and-indexing.markdown`
- `Slugs.markdown`
- `Import-Export.markdown`
- `Upgrading-a-site-to-a-new-version-of-Orchard.markdown`
- `Saving-scheduling-and-publishing-drafts.markdown`

### Release notes — forensics

One article per 1.x release. Useful when you want to know when a primitive was introduced or renamed:

- `Orchard-1-4-Release-Notes.markdown` → `Orchard-1-11-Release-Notes.markdown` (all majors)
- `Orchard-1-7-1`, `Orchard-1-7-2`, `Orchard-1-8-1`, `Orchard-1-8-2`, `Orchard-1-9-1`, `Orchard-1-9-2`, `Orchard-1-9-3`, `Orchard-1-10-1` … `Orchard-1-10-4` (point releases)
- `Patch-20150519.markdown`, `Patch-20150630.markdown`, `Patch-4-30-2013.markdown` — out-of-band security/stability patches

### Project / community / contributing

Less relevant to OC readers but part of the archive:

- `Contributing-patches.markdown`, `Contributing-a-module-or-theme-to-the-gallery.markdown`, `Contributing-documentation.markdown`
- `Filing-bugs.markdown`, `Bug-bash-1-18-2010.markdown`
- `Code-conventions.markdown`
- `Documentation-Style-Guidelines.markdown`, `Documentation-plan.markdown`
- `Feature-roadmap.markdown`
- `Merging-Pull-Requests.markdown`, `Reviewing-pull-requests` (see also OC's own contributor docs)
- `Security-Researcher-Acknowledgments.markdown`

### Infrastructure, deployment, tooling — ⚠️ mostly obsolete

1.x was Windows/.NET-Framework-centric. OC targets .NET / cross-platform. Treat these as archaeological:

- `Deploying-to-production.markdown`, `Deploying-Orchard-to-Windows-Azure.markdown`, `Whats-new-for-Windows-Azure-in-Orchard-1-7-1.markdown`
- `Using-Windows-Azure-Blob-Storage.markdown`, `Using-Windows-Azure-Cache.markdown`
- `Configuring-shared-hosting.markdown`, `Optimizing-Performance-of-Orchard-with-Shared-Hosting.markdown`
- `Setting-up-a-machine-key.markdown` (IIS-era concern)
- `Setting-up-a-source-enlistment.markdown`, `Setting-up-for-a-lesson.markdown`
- `Running-Orchard-on-Mono.markdown`
- `Continuous-integration.markdown`, `Automation-test-guidance.markdown`
- `Visual-Studio-extensions-and-snippets.markdown`, `VStemplate.markdown`
- `Working-with-Orchard-in-WebMatrix.markdown`
- `Using-the-command-line-interface.markdown`, `Command-line-scaffolding.markdown`
- `Compilation-Configuration-and-Language-Support.markdown`
- `Extension-Loaders.markdown`, `module-startup-code.markdown`
- `Manifest-files.markdown` — the old `.txt` manifest (now `ModuleAttribute` in OC)
- `Packaging-and-sharing-a-module.markdown`, `Packaging-and-sharing-themes.markdown`
- `Installing-and-upgrading-modules.markdown`, `Installing-modules-and-themes-from-the-gallery.markdown`, `Installing-themes.markdown`, `Browsing-the-gallery-web-site.markdown`, `Gallery-overview.markdown`, `Module-gallery-feeds.markdown`

### Specialised topics — read with caution

Specific domains. Some concepts survived to OC (caching strategy, localization, events, RSS), some didn't (WebAPI integration, XML-RPC):

- `Caching.markdown`
- `Configuring-email.markdown`
- `Localizing-modules.markdown`, `Using-the-localization-helpers.markdown`, `Creating-global-ready-applications.markdown`
- `Exposing-and-handling-events.markdown`
- `Content-Picker.markdown`
- `Custom-permissions.markdown`
- `Using-Rules-to-conditionally-display-content.markdown`
- `Using-different-view-engines.markdown`
- `Projection.markdown` — the Projections module (a 1.x native; OC has a reimagined take)
- `Workflows.markdown` — the workflows feature (OC has a close successor)
- `Widgets.markdown`
- `WebApi-In-Orchard.markdown`
- `Xml-Rpc.markdown`
- `Rss-atom.markdown`
- `Blogging-with-LiveWriter.markdown`
- `Linkback.markdown`
- `Adding-admin-menu-items.markdown`, `Adding-custom-admin-pages.markdown`, `Adding-code-to-themes.markdown`, `Adding-custom-settings.markdown`, `Adding-Custom-Settings-pre-1.8.markdown`
- `Creating-types-from-code.markdown`
- `Processing-client-side-assets.markdown`
- `UI-guidelines-for-module-authors.markdown`, `UI-guidelines-for-theme-authors.markdown`, `Orchard-Markup-Guidelines.markdown`
- `Themes.markdown`, `Themes-includes.markdown`, `Previewing-and-applying-a-theme.markdown`
- `A-few-interesting-extensibility-points.markdown`
- `Builtin-Features.markdown`
- `Orchard-dependencies-and-libraries.markdown`
- `Source-code-organization.markdown`
- `Fundamentals-doctype.markdown`
- `Definitions.markdown`
- `Troubleshooting.markdown`, `Common-Issues.markdown`, `Frequently-asked-questions.markdown`, `Developer-FAQ.markdown`
- `Making-a-Web-Site-Recipe.markdown`

### Meta / stubs

Very short articles or placeholders:

- `Archived-specs.markdown`
- `Community-resources.markdown`
- `Getting-involved-in-forums.markdown`
- `Orchard-TV.markdown`
- `Suggestions-for-New-Topics.markdown`
- `test.markdown` (literal stub)
- `Testplan.markdown`
- `Testing-modules.markdown` (if present)
- `Walkthroughs.markdown` (index-of)

---

## Where to look first

| If you want … | Start with |
|---|---|
| The original mental model for an OC primitive | `How-Orchard-works`, `Basic-Orchard-Concepts` |
| Why placement works the way it does | `Understanding-placement-info` |
| The shape system explained from scratch | `Accessing-and-rendering-shapes`, `Alternates` |
| Theming intent | `Anatomy-of-a-theme`, `Themes`, `Customizing-the-default-theme` |
| Content composition intent | `Creating-custom-content-types`, `Writing-a-content-part` |
| When a 1.x primitive was introduced | the corresponding `Orchard-1-N-Release-Notes` |
| A complete tutorial sequence | `Getting-Started-with-Modules-Part-1/2/3/4` |

---

## Known limits

- Articles are **not version-tagged** inside their own content — you often can't tell from the file whether it describes 1.4, 1.9, or 1.11 behaviour.
- External links frequently rot — codeplex.com, orchardproject.net, and associated forum domains.
- Admin-UI screenshots show the 1.x dashboard; OC's admin has been redesigned.
- Sample `.zip` files in `Attachments/` target 1.x and won't build against OC without rewriting.

*Archive, not reference. Use for understanding genealogy; cross-check OC source before trusting mechanism.*
