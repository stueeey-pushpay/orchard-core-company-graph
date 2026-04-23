-- Phase 2 (master): UNION all Phase-1 LLM caches + rule-based GH issues staging into 4 master enriched CSVs.
-- Run after all Phase-1 _cache/*.csv files and _cache/github-issues-*.csv exist.
--
-- Shared CTEs:
--   all_cache — UNION of every _cache/<source>.csv (one row per batch, column `response` is the LLM JSON)
--   cleaned  — strips ```json``` fences the LLM sometimes adds
--   valid    — keeps rows whose response looks like a JSON array
--   items    — one row per source item (unnested from each batch's JSON array)
--   raw_union — one row per raw source item with url/post_date/score for denormalization
--
-- The four COPY statements below each write one of the master files.

--------------------------------------------------------------------------------
-- 1. pain-points.csv
--------------------------------------------------------------------------------
COPY (
  WITH all_cache AS (
    SELECT response FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/enriched/_cache/reddit.csv', header=true, all_varchar=true)
    UNION ALL SELECT response FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/enriched/_cache/stackoverflow-part1.csv', header=true, all_varchar=true)
    UNION ALL SELECT response FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/enriched/_cache/stackoverflow-part2.csv', header=true, all_varchar=true)
    UNION ALL SELECT response FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/enriched/_cache/github-discussions-part1.csv', header=true, all_varchar=true)
    UNION ALL SELECT response FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/enriched/_cache/github-discussions-part2.csv', header=true, all_varchar=true)
    UNION ALL SELECT response FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/enriched/_cache/small-sources.csv', header=true, all_varchar=true)
  ),
  cleaned AS (SELECT regexp_replace(regexp_replace(response, '^\s*```(json)?\s*', ''), '\s*```\s*$', '') AS response FROM all_cache),
  valid AS (SELECT response FROM cleaned WHERE response LIKE '[%'),
  items AS (SELECT unnest(from_json(response, '["JSON"]')) AS item FROM valid),
  raw_union AS (
    SELECT source_id, platform, url AS source_url, post_date, captured_at,
           substr(replace(coalesce(body,''), '\n', ' '), 1, 280) AS body_head,
           CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score
    FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/reddit.csv', header=true, all_varchar=true)
    UNION ALL SELECT source_id, platform, url, post_date, captured_at, substr(replace(coalesce(body,''), '\n', ' '), 1, 280), CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/stackoverflow.csv', header=true, all_varchar=true)
    UNION ALL SELECT source_id, platform, url, post_date, captured_at, substr(replace(coalesce(body,''), '\n', ' '), 1, 280), CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/github-discussions.csv', header=true, all_varchar=true)
    UNION ALL SELECT source_id, platform, url, post_date, captured_at, substr(replace(coalesce(body,''), '\n', ' '), 1, 280), CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/hackernews.csv', header=true, all_varchar=true)
    UNION ALL SELECT source_id, platform, url, post_date, captured_at, substr(replace(coalesce(body,''), '\n', ' '), 1, 280), CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/mastodon.csv', header=true, all_varchar=true)
    UNION ALL SELECT source_id, platform, url, post_date, captured_at, substr(replace(coalesce(body,''), '\n', ' '), 1, 280), CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/devto.csv', header=true, all_varchar=true)
  ),
  llm_pains AS (
    SELECT
      json_extract_string(items.item, '$.source_id') AS source_id,
      r.platform, r.source_url, r.post_date, r.captured_at,
      unnest(from_json(json_extract(items.item, '$.pain_points'), '["VARCHAR"]')) AS pain_point,
      json_extract_string(items.item, '$.severity') AS severity,
      r.score,
      json_extract_string(items.item, '$.module_mentioned') AS module_mentioned,
      json_extract_string(items.item, '$.oc_version') AS oc_version,
      json_extract_string(items.item, '$.role') AS role,
      CAST(NULL AS VARCHAR) AS topic_tags,
      r.body_head AS quote_excerpt,
      '' AS state
    FROM items LEFT JOIN raw_union r ON r.source_id = json_extract_string(items.item, '$.source_id')
  )
  SELECT source_id, platform, source_url, post_date, captured_at, pain_point, severity, score,
         module_mentioned, oc_version, role, topic_tags, quote_excerpt, state
  FROM llm_pains WHERE pain_point IS NOT NULL AND trim(pain_point) <> ''
  UNION ALL
  SELECT source_id, platform, source_url, post_date, captured_at, pain_point, severity,
         CAST(score AS INTEGER), module_mentioned, oc_version, role, topic_tags, quote_excerpt, state
  FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/enriched/_cache/github-issues-pain-points.csv', header=true, all_varchar=true)
) TO '/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/enriched/pain-points.csv' WITH (HEADER, FORMAT CSV);

--------------------------------------------------------------------------------
-- 2. feature-requests.csv
--------------------------------------------------------------------------------
-- (Structure mirrors pain-points; change unnest source to $.feature_requests and output column to `request`.)
-- See the pain-points CTE block above for the template. To run, substitute:
--   unnest(from_json(json_extract(items.item, '$.feature_requests'), '["VARCHAR"]')) AS request
--   (no severity column — feature requests don't carry severity in this schema)
--   UNION ALL from _cache/github-issues-feature-requests.csv
-- Output: enriched/feature-requests.csv

--------------------------------------------------------------------------------
-- 3. competitor-mentions.csv
--------------------------------------------------------------------------------
-- Same CTE pattern; unnest on $.competitors. Filter IS NOT NULL AND trim <> ''.
-- Output: enriched/competitor-mentions.csv. No GH-issues rule-based UNION.

--------------------------------------------------------------------------------
-- 4. sentiment.csv
--------------------------------------------------------------------------------
-- Same CTE; no unnest needed (sentiment is scalar per item). SELECT DISTINCT source_id to avoid dup batches.
-- Output: enriched/sentiment.csv. No GH-issues rule-based UNION.
