#!/usr/bin/env bash
# extract-devto.sh — pulls dev.to articles tagged orchardcore / orchard-cms /
# orchardcms into research/customer/raw/devto.csv. API is unauth, markdown
# bodies, polite pagination.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="$ROOT/customer/raw/devto.csv"
STATE="$ROOT/customer/raw/extraction-state.json"
CAPTURED_AT="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

mkdir -p "$(dirname "$OUT")"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

TAGS=(
  "orchardcore"
  "orchard-cms"
  "orchardcms"
)

# 1) List articles by tag (summaries only).
for tag in "${TAGS[@]}"; do
  for page in $(seq 1 20); do
    url="https://dev.to/api/articles?tag=${tag}&per_page=100&page=${page}"
    file="$TMPDIR/list_${tag}_${page}.json"
    if ! curl -sS --compressed "$url" -o "$file"; then
      echo "devto: request failed for $url" >&2
      break
    fi
    count=$(jq -r '. | length' "$file" 2>/dev/null || echo 0)
    if [[ "$count" == "0" || -z "$count" ]]; then break; fi
    sleep 1
  done
done

# 2) Full-text search as well (covers articles whose tag isn't exactly one of the above).
for q in "orchard+core" "orchardcore" "orchardcms"; do
  for page in $(seq 1 10); do
    url="https://dev.to/api/articles/latest?per_page=100&page=${page}"
    # dev.to's public search isn't documented; fall back to tag listing only.
    # Keep loop body as a no-op to avoid noise.
    break
  done
done
unset q

# 3) For each article, fetch the full body_markdown (list endpoint returns summary only).
python3 - "$TMPDIR" <<'PY' > "$TMPDIR/ids.txt"
import glob, json, os, sys
tmp = sys.argv[1]
ids = set()
for path in sorted(glob.glob(os.path.join(tmp, "list_*.json"))):
    try:
        with open(path, "r", encoding="utf-8") as f:
            arr = json.load(f)
    except Exception:
        continue
    if not isinstance(arr, list): continue
    for a in arr:
        aid = a.get("id")
        if aid: ids.add(str(aid))
print("\n".join(sorted(ids)))
PY

while IFS= read -r id; do
  [[ -z "$id" ]] && continue
  file="$TMPDIR/article_${id}.json"
  url="https://dev.to/api/articles/${id}"
  curl -sS --compressed "$url" -o "$file" || true
  sleep 0.1
done < "$TMPDIR/ids.txt"

python3 - "$TMPDIR" "$OUT" "$CAPTURED_AT" <<'PY'
import csv, glob, json, os, sys

tmp, out, captured_at = sys.argv[1], sys.argv[2], sys.argv[3]

HDR = ["source_id","platform","url","captured_at","post_date","author","title","body","score","comment_count","labels_or_tags","reactions_count","comments_count","reading_time_minutes"]

def norm(s):
    if s is None: return ""
    return str(s).replace("\r","").replace("\n","\\n")

def flatten(s):
    if s is None: return ""
    return str(s).replace("\r","").replace("\n"," ")

rows = []
seen = set()
for path in sorted(glob.glob(os.path.join(tmp, "article_*.json"))):
    try:
        with open(path, "r", encoding="utf-8") as f:
            a = json.load(f)
    except Exception:
        continue
    if not isinstance(a, dict): continue
    aid = a.get("id")
    if not aid: continue
    sid = f"devto:{aid}"
    if sid in seen: continue
    seen.add(sid)
    title = a.get("title") or ""
    body = a.get("body_markdown") or a.get("description") or ""
    blob = (title + "\n" + body).lower()
    if "orchard" not in blob:
        continue
    tags = a.get("tag_list") or a.get("tags") or []
    if isinstance(tags, str):
        tags = [t.strip() for t in tags.split(",") if t.strip()]
    reactions = a.get("public_reactions_count") or a.get("positive_reactions_count") or 0
    comments = a.get("comments_count") or 0
    rt = a.get("reading_time_minutes") or 0
    rows.append({
        "source_id": sid,
        "platform": "devto",
        "url": a.get("url") or f"https://dev.to/{aid}",
        "captured_at": captured_at,
        "post_date": a.get("published_at") or a.get("created_at") or "",
        "author": ((a.get("user") or {}).get("username")) or "",
        "title": flatten(title),
        "body": norm(body),
        "score": reactions,
        "comment_count": comments,
        "labels_or_tags": "|".join(tags) if isinstance(tags, list) else str(tags),
        "reactions_count": reactions,
        "comments_count": comments,
        "reading_time_minutes": rt,
    })

with open(out, "w", encoding="utf-8", newline="") as f:
    w = csv.DictWriter(f, fieldnames=HDR, quoting=csv.QUOTE_MINIMAL, lineterminator="\n")
    w.writeheader()
    for r in rows:
        w.writerow(r)

print(f"devto: {len(rows)} rows -> {out}", file=sys.stderr)
PY

ROWS=$(python3 -c "import csv,sys; print(sum(1 for _ in csv.reader(open(sys.argv[1]))) - 1)" "$OUT")
python3 - "$STATE" "$ROWS" "$CAPTURED_AT" <<'PY'
import json, os, sys
state_path, rows, captured_at = sys.argv[1], int(sys.argv[2]), sys.argv[3]
state = {}
if os.path.exists(state_path):
    try:
        with open(state_path, "r", encoding="utf-8") as f:
            state = json.load(f)
    except Exception:
        state = {}
state.setdefault("sources", {})
state["sources"]["devto"] = {
    "captured_at": captured_at,
    "rows": rows,
    "query": "tags: orchardcore, orchard-cms, orchardcms (list + per-article fetch)",
}
with open(state_path, "w", encoding="utf-8") as f:
    json.dump(state, f, indent=2, sort_keys=True)
PY

echo "devto: done ($ROWS rows)"
