#!/usr/bin/env bash
# enrich.sh — Turn raw/*.csv into enriched/*.csv using RepoQL's ask() (LLM) + DuckDB SQL (rules).
#
# This script documents the pipeline. It does NOT execute SQL directly — RepoQL is the
# DuckDB engine that hosts the ask() scalar function, and SQL runs through the
# `mcp__rql__query` MCP tool (or the rql server's query endpoint).
#
# Two phases:
#   Phase 1  — per-source batched ask() calls → enriched/_cache/<source>.csv
#              Each row = one batch; each response = JSON array (one object per input row).
#              Uses scripts/sql/phase1-ask.sql as the template; substitute raw + output paths +
#              filter + row-slice for each source.
#   Phase 2a — rule-based GitHub issues (no LLM) via scripts/sql/phase2-rule-github-issues.sql.
#              Writes two _cache/github-issues-*.csv staging files.
#   Phase 2b — master UNION of LLM caches + GH issues rule-based staging via
#              scripts/sql/phase2-master.sql. Writes the 4 enriched/*.csv master files.
#
# Why the split: LLM calls are expensive and slow. Keeping responses in _cache lets you
# re-run Phase 2 (parsing, schema changes, filter tuning) without paying ask() cost again.
#
# Running the SQL:
#   • Through Claude: use the mcp__rql__query tool with the SQL file contents as the `sql` argument.
#   • Through the rql server directly: send the SQL to the query endpoint (see `rql --help`).
#
# Per-source Phase 1 substitutions used for this corpus (filter + row-slice):
#
#   reddit.csv       filter: tight OC substring match on title/body/subreddit      slice: TRUE (single pass)
#   stackoverflow.csv questions only (source_id NOT LIKE 'so:%:a%')                 slice: chunks of 500 rows
#   github-discussions.csv filter: length(body) > 100                               slice: chunks of 1000 rows
#   hackernews.csv   filter: tight OC substring match                               slice: TRUE
#   mastodon.csv     filter: TRUE (already tag-filtered by hashtag timeline)        slice: TRUE
#   devto.csv        filter: TRUE                                                   slice: TRUE
#
# The small sources (HN/Mastodon/Devto) were combined into one cache file
# (_cache/small-sources.csv) via a UNION in phase1-ask.sql — cheaper and batches cleanly.
#
# Replaying after a fresh extraction:
#   1. Run extract-*.sh scripts to populate raw/*.csv
#   2. For each source, run Phase 1 SQL (6 invocations producing 6 _cache files)
#   3. Run scripts/sql/phase2-rule-github-issues.sql
#   4. Run scripts/sql/phase2-master.sql (4 COPY statements producing 4 enriched files)
#   5. Verify row counts match extraction-state.json

set -euo pipefail
echo "enrich.sh — see inline docs above; run SQL via RepoQL."
echo ""
echo "Pipeline summary:"
echo "  raw/*.csv  → (ask) →  enriched/_cache/*.csv  → (SQL) →  enriched/*.csv"
echo ""
echo "SQL templates:"
for f in "$(dirname "$0")"/sql/*.sql; do
  echo "  - $f"
done
