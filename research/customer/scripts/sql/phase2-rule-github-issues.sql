-- Phase 2 (rule-based, no LLM): GitHub issues → pain-points + feature-requests staging.
-- Label-based classification is deterministic and free; LLM is unnecessary for structured data.
--   bug / bug :bug: / regression  → pain-point
--   enhancement                   → feature-request
-- Severity derives from P-labels, security label, reactions_plus1 count, comment_count.

-- Bug-labelled → pain-points staging
COPY (
  WITH src AS (
    SELECT source_id, platform, url, post_date, captured_at, title, body,
           CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score,
           state,
           CAST(coalesce(NULLIF(reactions_plus1,''),'0') AS INTEGER) AS plus1,
           CAST(coalesce(NULLIF(comment_count,''),'0') AS INTEGER) AS comments,
           string_split(coalesce(labels_or_tags,''), '|') AS labels_arr
    FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/github-issues.csv', header=true, all_varchar=true)
  )
  SELECT
    source_id, platform, url AS source_url, post_date, captured_at,
    title AS pain_point,
    CASE
      WHEN list_contains(labels_arr, 'P0') OR list_contains(labels_arr, 'security') THEN 'critical'
      WHEN list_contains(labels_arr, 'P1') OR plus1 >= 10 THEN 'significant'
      WHEN list_contains(labels_arr, 'P2') OR list_contains(labels_arr, 'P3') OR plus1 >= 3 OR comments >= 10 THEN 'minor'
      ELSE 'informational'
    END AS severity,
    score,
    coalesce(
      list_filter(labels_arr, l -> l IN (
        'OpenId','Workflows','Lucene','Media','GraphQL','Users','liquid','Liquid','Taxonomies','TheAdmin',
        'localization','Contents','Menu','Navigation','Recipes','Forms','Layers','Lists','Sitemaps',
        'Templates','Themes','YesSql','Deployment','Setup','Search','Admin','Elasticsearch','Azure','Docker'
      ))[1],
      NULL
    ) AS module_mentioned,
    NULL AS oc_version,
    'developer' AS role,
    array_to_string(list_filter(labels_arr, l -> l IN (
      'perf','ui/ux','security','docs','documentation','api','migration','localization','testing','release'
    )), '|') AS topic_tags,
    substr(replace(coalesce(body,''), '\n', ' '), 1, 280) AS quote_excerpt,
    state
  FROM src
  WHERE list_contains(labels_arr, 'bug')
     OR list_contains(labels_arr, 'bug :bug:')
     OR list_contains(labels_arr, 'regression')
) TO '/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/enriched/_cache/github-issues-pain-points.csv'
WITH (HEADER, FORMAT CSV);

-- Enhancement-labelled → feature-requests staging
COPY (
  WITH src AS (
    SELECT source_id, platform, url, post_date, captured_at, title, body,
           CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score,
           state,
           string_split(coalesce(labels_or_tags,''), '|') AS labels_arr
    FROM read_csv('/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/raw/github-issues.csv', header=true, all_varchar=true)
  )
  SELECT
    source_id, platform, url AS source_url, post_date, captured_at,
    title AS request,
    coalesce(
      list_filter(labels_arr, l -> l IN (
        'OpenId','Workflows','Lucene','Media','GraphQL','Users','liquid','Liquid','Taxonomies','TheAdmin',
        'localization','Contents','Menu','Navigation','Recipes','Forms','Layers','Lists','Sitemaps',
        'Templates','Themes','YesSql','Deployment','Setup','Search','Admin','Elasticsearch','Azure','Docker'
      ))[1],
      NULL
    ) AS module_mentioned,
    NULL AS oc_version,
    'developer' AS role,
    array_to_string(list_filter(labels_arr, l -> l IN (
      'perf','ui/ux','security','docs','documentation','api','migration','localization','testing','release'
    )), '|') AS topic_tags,
    substr(replace(coalesce(body,''), '\n', ' '), 1, 280) AS quote_excerpt,
    score,
    state
  FROM src
  WHERE list_contains(labels_arr, 'enhancement')
) TO '/Users/stuartwilson/Documents/Source/knowledge-graph/research/customer/enriched/_cache/github-issues-feature-requests.csv'
WITH (HEADER, FORMAT CSV);
