---
description: The essential essence of OrchardDoc — the Orchard 1.x documentation repository, its role in understanding Orchard Core, and where 1.x-era claims stop applying
tags: [gestalt, orcharddoc, heritage, orchard-1x, mental-model]
source:
  repo: OrchardCMS/OrchardDoc
  commit: 1452f0ac91bad95f13e2f06491cca0fddd89577f
---

# OrchardDoc — Gestalt

**What it is**: The canonical documentation repository for **Orchard 1.x** — roughly 180 markdown articles covering concepts, walkthroughs, tutorials, and release notes from the Orchard CMS on classic ASP.NET MVC.

**Why it exists here**: Many OC primitives — content types, parts, fields, shapes, placement, themes, widgets, workflows, handlers, drivers, permissions — were **named and shaped in Orchard 1.x**. The conceptual mental model survived the re-platform; the implementation did not. OrchardDoc is the archaeological record that explains why OC's vocabulary looks the way it does.

**Where it fits**: Heritage context, not primary source. Use it to understand genealogy and intent behind OC's naming and decomposition. Do **not** use it as the current reference — OC's implementation, hosting, persistence, and some handler APIs have diverged materially.

---

## Shape of the archive

```
OrchardDoc/
  docs/
    Documentation/       ← ~180 markdown articles (the main content)
    Walkthroughs/        ← Tutorial sequences, mostly with image attachments
    Attachments/         ← Screenshots and zipped sample projects
    Upload/              ← Older screenshot sets
    Styles/ Theme/ ...   ← Static-site theming for the docs site itself
  material/ rtd/ theme/  ← Documentation site layout assets (not content)
```

The 180 articles in `docs/Documentation/` split roughly into:

- **Concept / architecture** — `How-Orchard-works`, `Basic-Orchard-Concepts`, `Understanding-placement-info`, `Understanding-content-handlers`, `Understanding-data-access`, `Understanding-permissions`, `Alternates`, `Anatomy-of-a-theme`, `Templates`, `Template-files-and-their-locations`.
- **Walkthroughs** — `Getting-Started-with-Modules-Part-{1..4}`, `Building-a-hello-world-module`, `Writing-a-content-part`, `Writing-a-new-theme`, `Creating-custom-content-types`, `Creating-Custom-Forms`, `Creating-Dynamic-Forms`, `Walkthrough-Writing-An-Orchard-Module`.
- **Administrative** — `Getting-Started`, `Installing-Orchard`, `Setup`, `Getting-around-the-dashboard`, `Managing-users-and-roles`, `Modifying-site-settings`, `Media-management`.
- **Release notes** — one per 1.x release from `Orchard-1-4-Release-Notes` through `Orchard-1-11-Release-Notes`. Useful for tracing when concepts were introduced or changed.
- **Project / community** — `Contributing-patches`, `Filing-bugs`, `Code-conventions`, `Documentation-Style-Guidelines`, `Feature-roadmap`, `Merging-Pull-Requests`.
- **Azure / hosting** — `Deploying-Orchard-to-Windows-Azure`, `Using-Windows-Azure-Blob-Storage`, `Using-Windows-Azure-Cache`, `Configuring-shared-hosting`. Era-specific.

---

## What translates directly to OC

These concepts carry over with essentially the same meaning; the 1.x article is still conceptually useful background:

- **Content types, parts, fields** — same composition model, including the "types are composed from parts and fields at runtime" invariant.
- **Content items** — still JSON-ish documents (though backed by YesSql, not NHibernate records).
- **Shapes and placement** — the shape concept and the "where does the shape go" placement concern survived intact; the `placement.info` XML format was replaced by `placement.json` but the semantics (zones, alternates, wrappers, positioning) are the same.
- **Themes** — the "module-with-rendering-overrides" role and the `Anatomy-of-a-theme` mental model translate.
- **Drivers and handlers** — same pattern names, same separation between "respond to events" (handler) and "contribute shapes" (driver).
- **Widgets** — layer-based widget system conceptually survives (exact API changed).
- **Workflows** — event-driven activity graphs with blocking events.
- **Migrations** — per-feature schema evolution with `Create` and `UpdateFromN` still how OC does it, forward-only.
- **Features, modules, manifests** — feature-as-toggleable-unit-inside-a-module survived; `ModuleAttribute` replaces the `.txt` manifest format.
- **Permissions** — named permission declarations + role aggregation, same shape.

---

## What does NOT translate

Treat 1.x claims about these as **historical, not current**:

- **Data access.** Orchard 1.x ran NHibernate with ContentRecord/PartRecord tables per record type. OC uses YesSql: documents + projected indexes. The entire `Understanding-data-access` article describes an obsolete model. Same concepts ("content type", "part"); different mechanics underneath.
- **Hosting.** Orchard 1.x was ASP.NET MVC on .NET Framework, often IIS-hosted. OC is ASP.NET Core, cross-platform, Kestrel-by-default. Azure/IIS-specific guidance is era-specific.
- **Multi-tenancy model.** 1.x had an add-on multi-tenancy module; OC has multi-tenancy as a first-class primitive (`ShellHost`, `ShellContext`, `ShellScope`). The `Setting-up-a-multi-tenant-Orchard-site` article describes the older bolt-on approach.
- **Templating language.** 1.x used Razor primarily with `.cshtml` and a Tokens module for substitution. OC adds Liquid (via Fluid) as a first-class template language and positions it, not Tokens, as the primary runtime substitution mechanism.
- **Module packaging.** 1.x had a Module Gallery with `.nupkg`-like packages you'd upload via the admin. OC modules are NuGet packages and/or MSBuild-imported projects; there's no runtime "install from gallery" for the core CMS.
- **Command-line / scaffolding.** 1.x shipped an `orchard.exe` command-line scaffolding tool with PowerShell-esque commands. OC uses standard `dotnet` tooling; 1.x articles about `Command-line-scaffolding` and `Using-the-command-line-interface` don't apply.
- **API surface.** `IContentManager`, `IOrchardServices`, `WorkContext` existed in 1.x with different shapes. OC's `IContentManager` survives in name with a similar-but-evolved API; `IOrchardServices` and `WorkContext` did not carry over.
- **Records.** 1.x had `ContentRecord`, `PartRecord`, and custom record types per part. OC has no records — everything is a YesSql document with projection indexes.

---

## How to use this as a reference

1. **Start from an OC concept** (e.g. `Placement`, `Shape`, `Migration`). The name is almost certainly inherited. The OC concept capsule already captures the current semantics.
2. **If you want the historical intent** — why the primitive exists, what problem it solves — a 1.x article often states it more plainly than OC's reference docs. Read for *intent*, not *implementation*.
3. **If a 1.x article describes a mechanism** (how content records are stored; how the command-line tool works; how multi-tenancy is bolted on), **cross-check** against OC source before trusting it.
4. **Release notes are forensics.** If you want to know when a primitive was added or why a name changed, the 1.x release notes chain walks you through the 1.4 → 1.11 evolution.

---

## Constraints to remember

- **No ongoing maintenance.** The repository is an archive. Articles will not update for OC behaviour.
- **Screenshots are 1.x admin UI.** Visual guidance is UI-anchored and the admin has been redesigned in OC.
- **Sample zips target 1.x.** Downloadable samples won't compile against OC.
- **External links may rot.** Many articles link to codeplex, orchardproject.net, and other defunct domains.

---

## Deeper

- [OrchardDoc repository map](./repository-map.md) — annotated tree of the archive
- [OrchardCore terminology](../../terminology.md) — current vocabulary, with heritage terms flagged
- [OrchardCore gestalt](../OrchardCore/gestalt.md) — the system this heritage seeded

*Orchard 1.x is the language OC was written in. OrchardDoc is the dictionary of that language. Use it to understand meaning; cross-check before relying on mechanism.*
