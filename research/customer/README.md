---
description: Customer feedback corpus on Orchard Core — verbatim extracts from public sources plus queryable enrichments for "what hurts them / what do they want"
tags: [research, customer, feedback, orchardcore, corpus]
audience: { human: 30, agent: 70 }
purpose: { research: 80, reference: 20 }
---

# Orchard Core Customer Feedback

Raw customer voice for Orchard Core, captured from public sources. Supports build/design decisions: *what do users want, and what hurts them?*

This is data, not synthesis. Rows are verbatim or near-verbatim extracts with source URLs for re-verification. Enriched tables are derived — they answer specific questions and are regeneratable from `raw/`.

---

## Structure

```
research/customer/
├── raw/                           # verbatim extracts, one CSV per source
│   ├── github-issues.csv          # all 18 indexed OC repos, open + closed
│   ├── github-discussions.csv     # GitHub Discussions threads
│   ├── reddit.csv                 # r/dotnet, r/orchardcms, search results
│   ├── stackoverflow.csv          # tag:orchardcms + related
│   ├── hackernews.csv             # Algolia HN search
│   ├── devto.csv                  # dev.to articles tagged orchardcore
│   ├── mastodon.csv               # fediverse mentions (best-effort)
│   └── extraction-state.json      # last-run timestamps + cursors per source
├── enriched/
│   ├── signals.csv                # PRIMARY — one row per source item, themes pipe-joined
│   └── views/                     # pre-exploded convenience tables (fan-out, one row per theme)
│       ├── pain-points.csv
│       ├── feature-requests.csv
│       ├── competitor-mentions.csv
│       └── sentiment.csv
└── scripts/                       # extraction + enrichment
    ├── extract-*.sh               # one per source
    ├── enrich.sh                  # pipeline overview
    └── sql/                       # replayable SQL templates
        ├── phase1-ask.sql
        ├── phase2-rule-github-issues.sql
        └── phase2-master.sql
```

---

## Entry points

| Question | Start here | Rows |
|---|---|---:|
| **All signals, one row per source** | [`enriched/signals.csv`](./enriched/signals.csv) | **6 656** |
| What hurts my customers? (exploded) | [`enriched/views/pain-points.csv`](./enriched/views/pain-points.csv) | 6 355 |
| What do they want built? (exploded) | [`enriched/views/feature-requests.csv`](./enriched/views/feature-requests.csv) | 1 881 |
| Who are they comparing us to? (exploded) | [`enriched/views/competitor-mentions.csv`](./enriched/views/competitor-mentions.csv) | 282 |
| How do they feel overall? (exploded) | [`enriched/views/sentiment.csv`](./enriched/views/sentiment.csv) | 3 945 |
| What's the raw post? | follow `source_url` on any row back to the `raw/*.csv` row | — |

### Synthesised themes

Human-readable syntheses of the major patterns in the data, every claim linked to a source row:

| Theme | Doc |
|---|---|
| Display & templating (915) | [`themes/display-and-templating.md`](./themes/display-and-templating.md) |
| Content modeling (779) | [`themes/content-modeling.md`](./themes/content-modeling.md) |
| Media & assets (381) | [`themes/media-and-assets.md`](./themes/media-and-assets.md) |
| Search & indexing (346) | [`themes/search-and-indexing.md`](./themes/search-and-indexing.md) |
| Auth & identity (338) | [`themes/auth-and-identity.md`](./themes/auth-and-identity.md) |
| Deployment & ops (300) | [`themes/deployment-and-ops.md`](./themes/deployment-and-ops.md) |
| Headless & GraphQL (285) | [`themes/headless-and-graphql.md`](./themes/headless-and-graphql.md) |
| Workflows (228) | [`themes/workflows.md`](./themes/workflows.md) |
| Migration & upgrades (227) | [`themes/migration-and-upgrades.md`](./themes/migration-and-upgrades.md) |
| Multi-tenancy (203) | [`themes/multi-tenancy.md`](./themes/multi-tenancy.md) |
| Documentation & learning curve (202) | [`themes/documentation-and-learning-curve.md`](./themes/documentation-and-learning-curve.md) |
| Competitive landscape | [`themes/competitive-landscape.md`](./themes/competitive-landscape.md) |

Full index: [`themes/README.md`](./themes/README.md).

**`signals.csv` is the canonical table** — one row per public post/issue/question, with `pain_points`, `feature_requests`, and `competitors` stored as `' | '`-separated strings. Use this when you want to scan or aggregate without each post fanning out to many rows.

**`views/*.csv`** are pre-exploded convenience tables — one row per detected theme. They're easier to GROUP BY / ORDER BY for ranking queries (top pain modules, most-mentioned competitors) but repeat `source_url`, `post_date`, etc. for every theme on that post. Derivable from `signals.csv` via DuckDB:

```sql
-- Explode signals.csv → one row per pain point
SELECT source_id, platform, source_url, post_date, severity, module_mentioned, score, state,
       trim(pain) AS pain_point
FROM read_csv('enriched/signals.csv', header=true, all_varchar=true),
     unnest(string_split(pain_points, ' | ')) AS t(pain)
WHERE pain_points <> '' AND trim(pain) <> '';
```

### Raw corpus

| Source | Rows | File |
|---|---:|---|
| GitHub issues (18 repos) | 8 014 | [`raw/github-issues.csv`](./raw/github-issues.csv) |
| Stack Overflow (questions + answers, 4 tags) | 3 667 | [`raw/stackoverflow.csv`](./raw/stackoverflow.csv) |
| GitHub Discussions (18 repos) | 2 048 | [`raw/github-discussions.csv`](./raw/github-discussions.csv) |
| Hacker News (Algolia search) | 451 | [`raw/hackernews.csv`](./raw/hackernews.csv) |
| Reddit (posts + comments, multi-sub search) | 354 | [`raw/reddit.csv`](./raw/reddit.csv) |
| Mastodon (hashtag timeline) | 7 | [`raw/mastodon.csv`](./raw/mastodon.csv) |
| dev.to (orchardcore tag) | 1 | [`raw/devto.csv`](./raw/devto.csv) |
| **Total raw** | **14 542** | — |

Per-repo breakdown and cursors: [`raw/extraction-state.json`](./raw/extraction-state.json).

Query with DuckDB / RepoQL:

```sql
-- Most-upvoted unresolved pain points (one row per theme → use the view)
SELECT pain_point, severity, score, source_url
FROM read_csv('enriched/views/pain-points.csv')
WHERE severity IN ('critical', 'significant') AND state <> 'closed'
ORDER BY score DESC LIMIT 50;

-- Feature requests by module
SELECT module_mentioned, COUNT(*) AS asks, SUM(score) AS weight
FROM read_csv('enriched/views/feature-requests.csv')
WHERE module_mentioned IS NOT NULL
GROUP BY module_mentioned ORDER BY weight DESC;

-- Who comes up most as an alternative
SELECT competitor, COUNT(*) AS mentions
FROM read_csv('enriched/views/competitor-mentions.csv')
GROUP BY competitor ORDER BY mentions DESC;

-- Sentiment distribution by platform (one row per source → use signals.csv directly)
SELECT platform, sentiment, COUNT(*) AS n
FROM read_csv('enriched/signals.csv')
WHERE sentiment IS NOT NULL GROUP BY platform, sentiment ORDER BY platform, n DESC;

-- Posts mentioning a specific module
SELECT source_url, pain_points, feature_requests
FROM read_csv('enriched/signals.csv')
WHERE module_mentioned = 'Workflows' AND severity IN ('critical','significant')
ORDER BY score DESC;
```

---

## Schemas

### Core columns (every `raw/*.csv`)

| Column | Type | Description |
|---|---|---|
| `source_id` | string | Platform-specific unique id (e.g. `gh:orchardcms/OrchardCore#16234`) |
| `platform` | enum | `github-issue`, `github-discussion`, `reddit`, `stackoverflow`, `hackernews`, `devto`, `mastodon` |
| `url` | string | Link back to the source post (re-verification) |
| `captured_at` | ISO 8601 | When this row was extracted |
| `post_date` | ISO 8601 | When the source was posted |
| `author` | string | Author handle (public) |
| `title` | string | Post title or first line |
| `body` | text | Full body, markdown preserved where possible |
| `score` | int | Normalized strength signal: upvotes, reactions, +1s |
| `comment_count` | int | Replies/comments on the source |
| `labels_or_tags` | string | Pipe-separated labels/tags |

### `raw/github-issues.csv` (extras)

`repo, number, state, author_association, closed_at, milestone, assignees, is_pr, linked_prs, reactions_plus1, reactions_minus1, reactions_heart, reactions_hooray, reactions_confused, reactions_rocket, reactions_eyes, reactions_laugh, first_response_days, resolution_days`

### `raw/github-discussions.csv` (extras)

`repo, number, category, is_answered, answer_chosen_at`

### `raw/reddit.csv` (extras)

`subreddit, post_type (post|comment), parent_id`

### `raw/stackoverflow.csv` (extras)

`question_id, is_answered, accepted_answer_id, view_count, answer_count`

### `raw/hackernews.csv` (extras)

`story_id, points, num_comments`

### `raw/devto.csv` (extras)

`reactions_count, comments_count, reading_time_minutes`

### `raw/mastodon.csv` (extras)

`instance, favourites, reblogs, replies`

---

### `enriched/signals.csv` (primary)

| Column | Description |
|---|---|
| `source_id` | FK → `raw/*.csv` (one row per source item — no duplicates) |
| `platform`, `source_url`, `post_date`, `captured_at` | denormalized for standalone querying |
| `pain_points` | `' | '`-separated strings; empty if none detected |
| `feature_requests` | `' | '`-separated strings; empty if none detected |
| `competitors` | `' | '`-separated strings; empty if none detected |
| `sentiment` | `positive` \| `mixed` \| `negative` \| null (null for rule-based GH issues) |
| `severity` | `critical` \| `significant` \| `minor` \| `informational` |
| `module_mentioned` | OC module if identifiable (e.g. `Contents`, `Workflows`, `Media`) |
| `oc_version` | Version mentioned |
| `role` | User role if identifiable |
| `score` | Source upvotes/reactions — louder signal |
| `quote_excerpt` | Verbatim snippet ≤300 chars |
| `state` | GitHub only: `open` / `closed` |
| `method` | `llm` (free-text ask()) or `rule` (GitHub label-based) |

### `enriched/views/pain-points.csv`, `views/feature-requests.csv`, `views/competitor-mentions.csv`, `views/sentiment.csv`

Pre-exploded fan-out of `signals.csv` — one row per detected theme. Same columns as `signals.csv` except:

- `views/pain-points.csv`: `pain_points` becomes scalar `pain_point`, one per row
- `views/feature-requests.csv`: `feature_requests` becomes scalar `request`
- `views/competitor-mentions.csv`: `competitors` becomes scalar `competitor` + `context` + `sentiment` + `quote_excerpt`
- `views/sentiment.csv`: scalar `sentiment` + `rationale`

Use `signals.csv` for aggregates and scanning; use `views/*.csv` when you specifically want to GROUP BY or ORDER BY a theme field.

---

## Enrichment method

Two paths:

- **Rule-based** (GitHub issues, 2 714 signals). Labels tell the story — `bug`/`bug :bug:`/`regression` → pain-point; `enhancement` → feature-request. Severity derives from `P0`/`P1`/`P2`/`P3` + `security` label + `reactions_plus1` + `comment_count`. Module from the first matching module-label on the issue. No LLM needed, runs in ~500 ms.
- **LLM-synthesized** (social/forum free text, 5 522 signals). One `ask()` call per batch of 10 rows returns a JSON array — each object carries `pain_points[]`, `feature_requests[]`, `competitors[]`, `sentiment`, `severity`, `module_mentioned`, `oc_version`, `role`. Responses are cached under `enriched/_cache/` so parsing can be re-run without paying for the LLM again.

`source_id` links every enriched row back to its `raw/` row — no enriched claim is unverifiable.

**SQL templates**: [`scripts/sql/phase1-ask.sql`](./scripts/sql/phase1-ask.sql), [`scripts/sql/phase2-rule-github-issues.sql`](./scripts/sql/phase2-rule-github-issues.sql), [`scripts/sql/phase2-master.sql`](./scripts/sql/phase2-master.sql). The enrichment pipeline runs through RepoQL (DuckDB with `ask()` exposed as a scalar) — no separate engine needed.

---

## Evidence hierarchy

| Level | Source type | Use for |
|---|---|---|
| 📄 | GitHub issues with labels + reactions | Highest confidence — labelled by maintainers, voted by users |
| 📝 | GitHub Discussions, Stack Overflow answered questions | High — community-validated |
| 💬 | Reddit, HN, dev.to, Mastodon | Medium — single-voice opinions; corroborate across sources |
| 🕰️ | Old posts (>2 years) | Treat as historical — may have been addressed |

---

## Source incentives (catalogue before trusting)

- **GitHub issues** — reporters want their bug fixed; feature requests reflect individual need, not population need. Reactions_plus1 moves it toward population signal.
- **Stack Overflow** — questioners are stuck; high-view questions = common stuck-points. Bias toward dev-side pain, not content-editor pain.
- **Reddit/HN** — self-selected, often frustrated or evangelistic. High upvotes reflect subreddit culture, not market share. Compare to broader `.NET CMS` discussions for baseline.
- **dev.to** — authors are often new to the tech and writing to learn; tutorials skew positive. Low weight on sentiment.
- **Mastodon** — niche tech audience; low volume but candid.

---

## Gaps + known issues

- **Reddit noise**: [`raw/reddit.csv`](./raw/reddit.csv) contains 354 rows but the extraction substring-filtered on `orchard` (loose). Only ~32 rows actually concern Orchard Core CMS — the rest are fruit-orchard, barn renovation, Orchard (record label), surname posts. Enrichment applies the tight filter (`orchard core|orchardcore|orchardcms|r/orchardcms|r/orchardcore`) before calling `ask()`, so the master enriched CSVs are clean — but if you query `raw/reddit.csv` directly, filter yourself.
- **HN noise**: similar story — 451 rows in [`raw/hackernews.csv`](./raw/hackernews.csv), only 3 are actually Orchard Core.
- **LLM over-inclusion**: `ask()` occasionally extracts a pain point from surrounding context rather than the actual Orchard Core concern (e.g. *"User has not had much luck with apprenticeships"* in a post asking whether Orchard Core is worth learning). Treat individual rows as leads; aggregate signals (count per module, severity distribution) are trustworthy.
- **GitHub issues have no `sentiment` or `competitor_mentions`** in the enriched tables — rule-based classification can't infer these without reading free text. If you need them, run a Phase 1 `ask()` pass over high-signal GitHub issues (large `reactions_plus1`, many comments).
- **Private feedback**: no access to paid support tickets, partner NDA channels, or Discord. Corpus is public-internet only.
- **Non-English sources**: English-first. Translations not attempted.
- **Video content**: YouTube comments require API key and are not captured. Conference Q&A not transcribed.
- **X/Twitter**: API paid; skipped. Mastodon captures a tiny overlap.
- **Selection bias**: silent majority doesn't post. Corpus overrepresents frustrated and enthusiastic voices.

---

## Refresh

Every script is idempotent and records cursors in `raw/extraction-state.json`. Re-running pulls deltas only (where source supports it) or de-dupes on `source_id`. Enrichment regenerates from `raw/` — never hand-edited.

---

*Source-of-truth for every claim is the `url` column. If you can't re-open the link, treat the row as stale.*
