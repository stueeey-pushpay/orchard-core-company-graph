-- Phase 1: per-source LLM enrichment via RepoQL's ask() scalar function.
-- Runs batches of 10 raw rows through ask() and writes JSON responses to _cache/<source>.csv.
-- Replace <RAW_CSV>, <OUT_CSV>, <FILTER_SQL>, <ROW_SLICE> placeholders per source.
--
-- Example — Reddit, tight OC filter, single pass:
--   <RAW_CSV>  = /abs/path/research/customer/raw/reddit.csv
--   <OUT_CSV>  = /abs/path/research/customer/enriched/_cache/reddit.csv
--   <FILTER_SQL> = lower(coalesce(body,'')||' '||coalesce(title,'')) LIKE '%orchard core%'
--                  OR lower(coalesce(body,'')||' '||coalesce(title,'')) LIKE '%orchardcore%'
--                  OR lower(coalesce(body,'')||' '||coalesce(title,'')) LIKE '%orchardcms%'
--   <ROW_SLICE> = TRUE           -- or: rn <= 500 for chunking large sources (SO, GH discussions)
--
-- The PROMPT block is kept identical across sources so the downstream parser (phase2)
-- handles every response uniformly. Column names in the JSON response MUST match the
-- fields phase2 extracts: source_id, pain_points[], feature_requests[], competitors[],
-- sentiment, severity, module_mentioned, oc_version, role.

COPY (
  WITH filtered AS (
    SELECT source_id, platform, url,
           coalesce(title, '') AS title,
           substr(replace(coalesce(body, ''), '\n', ' '), 1, 1500) AS body_excerpt,
           row_number() OVER (ORDER BY source_id) AS rn
    FROM read_csv('<RAW_CSV>', header=true, all_varchar=true)
    WHERE <FILTER_SQL>
  ),
  batches AS (
    SELECT CAST((rn - 1) / 10 AS INTEGER) AS batch_id,
           json_group_array(
             json_object('source_id', source_id, 'title', title, 'body', body_excerpt)
           ) AS input_json
    FROM filtered
    WHERE <ROW_SLICE>
    GROUP BY CAST((rn - 1) / 10 AS INTEGER)
  )
  SELECT
    batch_id,
    ask(
      input_json,
      'For each input row (public post about Orchard Core CMS, a modular multi-tenant ASP.NET Core CMS framework), extract signals. Return ONLY a JSON array, no prose, no markdown fences. Per input row output an object with keys: source_id (copy from input), pain_points (array of one-sentence strings describing concrete problems/pain; must be verifiable from title/body), feature_requests (array of one-sentence strings describing things they explicitly want built; NOT how-to questions), competitors (array of strings; names of other CMS/frameworks mentioned as comparisons or alternatives), sentiment (exactly one of: positive, mixed, negative), severity (exactly one of: critical, significant, minor, informational), module_mentioned (string or null; Orchard Core module/feature like Contents, Media, Workflows, Multi-tenancy, GraphQL, Liquid, Display, YesSql, OpenId, Migrations), oc_version (string or null), role (string or null; one of: developer, content editor, admin, tenant host). Use empty arrays or null when nothing applies. Never invent details not present in the input. For rows that are clearly not about Orchard Core CMS (e.g. fruit orchards, unrelated brands), output empty arrays and sentiment=informational.',
      3500
    ) AS response
  FROM batches
) TO '<OUT_CSV>' WITH (HEADER, FORMAT CSV);
