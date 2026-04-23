-- Phase 2 (canonical): build enriched/signals.csv — one row per source item.
-- Themes (pain_points, feature_requests, competitors) are stored as ' | '-separated strings
-- instead of fanned out into separate rows. This is the recommended primary table.
--
-- The four views/*.csv files are derivable from this (see README.md query examples).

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
    SELECT source_id, platform, url AS source_url, post_date, captured_at, substr(replace(coalesce(body,''), '\n', ' '), 1, 280) AS body_head, CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/reddit.csv', header=true, all_varchar=true)
    UNION ALL SELECT source_id, platform, url, post_date, captured_at, substr(replace(coalesce(body,''), '\n', ' '), 1, 280), CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/stackoverflow.csv', header=true, all_varchar=true)
    UNION ALL SELECT source_id, platform, url, post_date, captured_at, substr(replace(coalesce(body,''), '\n', ' '), 1, 280), CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/github-discussions.csv', header=true, all_varchar=true)
    UNION ALL SELECT source_id, platform, url, post_date, captured_at, substr(replace(coalesce(body,''), '\n', ' '), 1, 280), CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/hackernews.csv', header=true, all_varchar=true)
    UNION ALL SELECT source_id, platform, url, post_date, captured_at, substr(replace(coalesce(body,''), '\n', ' '), 1, 280), CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/mastodon.csv', header=true, all_varchar=true)
    UNION ALL SELECT source_id, platform, url, post_date, captured_at, substr(replace(coalesce(body,''), '\n', ' '), 1, 280), CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/devto.csv', header=true, all_varchar=true)
  ),
  llm_signals AS (
    SELECT
      json_extract_string(items.item, '$.source_id') AS source_id,
      r.platform, r.source_url, r.post_date, r.captured_at,
      array_to_string(from_json(json_extract(items.item, '$.pain_points'), '["VARCHAR"]'), ' | ') AS pain_points,
      array_to_string(from_json(json_extract(items.item, '$.feature_requests'), '["VARCHAR"]'), ' | ') AS feature_requests,
      array_to_string(from_json(json_extract(items.item, '$.competitors'), '["VARCHAR"]'), ' | ') AS competitors,
      json_extract_string(items.item, '$.sentiment') AS sentiment,
      json_extract_string(items.item, '$.severity') AS severity,
      json_extract_string(items.item, '$.module_mentioned') AS module_mentioned,
      json_extract_string(items.item, '$.oc_version') AS oc_version,
      json_extract_string(items.item, '$.role') AS role,
      r.score, r.body_head AS quote_excerpt, '' AS state, 'llm' AS method
    FROM items LEFT JOIN raw_union r ON r.source_id = json_extract_string(items.item, '$.source_id')
  ),
  gh_pains AS (SELECT source_id, platform, source_url, post_date, captured_at, pain_point, severity, module_mentioned, oc_version, role, score, quote_excerpt, state FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/enriched/_cache/github-issues-pain-points.csv', header=true, all_varchar=true)),
  gh_feats AS (SELECT source_id, request, module_mentioned, score FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/enriched/_cache/github-issues-feature-requests.csv', header=true, all_varchar=true)),
  gh_signals AS (
    SELECT coalesce(p.source_id, f.source_id) AS source_id,
      'github-issue' AS platform, p.source_url, p.post_date, p.captured_at,
      coalesce(p.pain_point, '') AS pain_points,
      coalesce(f.request, '') AS feature_requests,
      '' AS competitors, NULL AS sentiment,
      coalesce(p.severity, 'informational') AS severity,
      coalesce(p.module_mentioned, f.module_mentioned) AS module_mentioned,
      p.oc_version, p.role,
      CAST(coalesce(p.score, f.score, '0') AS INTEGER) AS score,
      coalesce(p.quote_excerpt, '') AS quote_excerpt,
      coalesce(p.state, '') AS state, 'rule' AS method
    FROM gh_pains p FULL OUTER JOIN gh_feats f ON p.source_id = f.source_id
  ),
  all_signals AS (
    SELECT * FROM llm_signals
    UNION ALL SELECT source_id, platform, source_url, post_date, captured_at, pain_points, feature_requests, competitors, sentiment, severity, module_mentioned, oc_version, role, score, quote_excerpt, state, method FROM gh_signals
  )
  -- Dedup: LLM caches can contain the same source_id twice if a batch was retried.
  -- Keep the row with the most signal (longest concatenation of pain_points + feature_requests).
  SELECT * EXCLUDE(rn) FROM (
    SELECT *, row_number() OVER (PARTITION BY source_id ORDER BY (length(coalesce(pain_points,'')) + length(coalesce(feature_requests,''))) DESC) AS rn
    FROM all_signals
  ) WHERE rn = 1
) TO '/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/enriched/signals.csv'
WITH (HEADER, FORMAT CSV);
