# Situational Awareness

This repository is the Orchard Core knowledge graph. A map, not the territory — the territory lives in indexed source repositories reachable through RepoQL. Read from there, record here.

---

## What's in the graph

A map by kind, not a file list. Named artefacts with unique roles get called out; everything else is described as "here lies ...".

- **[`README.md`](./README.md)** — repo front door. What Orchard Core is and how the graph is organised, for a first-time reader.
- **[`terminology.md`](./terminology.md)** — the vocabulary. Same-word-different-meaning disambiguation with cross-links to depth.
- **[`how-it-works.md`](./how-it-works.md)** — the graph's operating principles: verifiability, evidence hierarchy, source criticism, the flywheel that keeps it trustworthy.
- **`repositories/<repo>/`** — per-repository knowledge. Currently populated: `OrchardCore/`. Each folder contains:
  - Here lies the **gestalt** (`gestalt.md`) — one-page mental model for that repo. The essential essence that enables reasoning, not comprehensive coverage.
  - Here lies the **repository map** — an annotated folder tree with conventions and landmarks for that repo's source layout.
  - Here lie the **concept capsules** — one file per primitive (Tenant, Module, Shape, Workflow, …) in `{Invariant / Example / Depth}` format with source-linked claims.
  - Here lie the **runtime flows** — one file per significant end-to-end sequence (display, activation, save, workflow execution) in `{Trigger / Stages / Termination}` format with source-linked actors.
- **[`research/`](./research/)** — here lies ecosystem context: organisation, competitive, market-trend, and customer research. See [`research/README.md`](./research/README.md) for the breakdown.
- **`guidance/`** — here will live authoring and tool guidance (not yet populated).

---

## What's in the indexed territory

These are queryable today through RepoQL as `github://<org>/<repo>`:

**OrchardCMS (official):**
- `OrchardCore` — the framework and CMS
- `OrchardCore.Commerce`, `OrchardCore.Commerce.Translations`
- `OrchardCore.Translations`
- `OrchardCore.Samples`, `OrchardCore.Extensions`
- `OrchardCore.Website`, `TryOrchardCore`
- `modules`, `themes` (small meta-repos)
- `OrchardDoc` (Orchard 1.x documentation, pulled in as a transitive)

**OrchardCoreContrib (community):**
- `OrchardCoreContrib` — shared APIs
- `OrchardCoreContrib.Modules` — community modules
- `OrchardCoreContrib.Themes`
- `OrchardCoreContrib.Testing`
- `OrchardCoreContrib.PoExtractor`
- `OrchardCoreContrib.Samples`
- `OrchardCoreContrib.Translations`

If you need a repository that is not yet indexed, ask the user before importing — imports consume time and budget. Verify with `SELECT source, COUNT(*) FROM Files GROUP BY source` before re-importing.

---

## Shape of the territory

Enough of a sketch to extrapolate from; verify any specific claim against the source.

- **Framework** — the host, tenancy, modules infrastructure, content management primitives, display management. Lives in `github://orchardcms/OrchardCore`.
- **Modules** — composable features that plug into the framework. Some ship in the core repository; others live in `OrchardCoreContrib.Modules` and elsewhere in the ecosystem.
- **Recipes** — declarative setup sequences (content types, menus, users, features) executed at tenant activation or upgrade.
- **Themes** — presentation layers that consume what modules surface through the display system.
- **Heritage** — Orchard 1.x preceded Orchard Core. Many conventions, vocabularies, and module shapes originate there; `OrchardDoc` covers the 1.x era.

A deeper model will live in `gestalt.md` when written.

---

## Tools that apply here

- **RepoQL** — semantic and structural access to the indexed source. Find things across files, treat CSV/JSON/Parquet as queryable tables, import new repos via `mcp__rql__import`, check status via `mcp__rql__command` (`host status`, `dashboard`).

No production telemetry, issue tracking, or customer-support tools apply — this is a knowledge graph for an open-source framework, not a running service.

---

## Gotchas

- RepoQL finds things more efficiently than built-in file tools; default to using it for anything that spans files.
- RepoQL treats CSV, JSON, and Parquet files as queryable tables — use SQL against them directly.
- Importing repositories is expensive; check `Files` grouped by `source` before re-importing.
- `.claude/` content here is repo-local. Not designed to be portable to other projects; specificity is a feature.
