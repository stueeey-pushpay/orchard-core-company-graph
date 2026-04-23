#!/usr/bin/env bash
# extract-hackernews.sh — pulls HN stories + comments mentioning Orchard Core
# via the Algolia HN Search API into research/customer/raw/hackernews.csv.
# No auth, no hard rate limit (polite paging).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="$ROOT/customer/raw/hackernews.csv"
STATE="$ROOT/customer/raw/extraction-state.json"
CAPTURED_AT="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

mkdir -p "$(dirname "$OUT")"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

QUERIES=(
  "orchard core"
  "orchardcms"
  "orchardcore"
)

for q in "${QUERIES[@]}"; do
  qenc=$(python3 -c "import urllib.parse,sys;print(urllib.parse.quote_plus(sys.argv[1]))" "$q")
  for tag in story comment; do
    for page in $(seq 0 10); do
      url="https://hn.algolia.com/api/v1/search?query=${qenc}&hitsPerPage=100&tags=${tag}&page=${page}"
      file="$TMPDIR/hn_${q// /_}_${tag}_${page}.json"
      if ! curl -sS --compressed "$url" -o "$file"; then
        echo "hn: request failed for $url" >&2
        break
      fi
      nbPages=$(jq -r '.nbPages // 0' "$file" 2>/dev/null || echo 0)
      hits=$(jq -r '.hits | length' "$file" 2>/dev/null || echo 0)
      if [[ "$hits" == "0" ]]; then break; fi
      if (( page >= nbPages - 1 )); then break; fi
      sleep 1
    done
  done
done

python3 - "$TMPDIR" "$OUT" "$CAPTURED_AT" <<'PY'
import csv, glob, json, os, sys

tmp, out, captured_at = sys.argv[1], sys.argv[2], sys.argv[3]

HDR = ["source_id","platform","url","captured_at","post_date","author","title","body","score","comment_count","labels_or_tags","story_id","points","num_comments"]

def norm(s):
    if s is None: return ""
    return str(s).replace("\r","").replace("\n","\\n")

def flatten(s):
    if s is None: return ""
    return str(s).replace("\r","").replace("\n"," ")

rows = []
seen = set()
for path in sorted(glob.glob(os.path.join(tmp, "hn_*.json"))):
    try:
        with open(path, "r", encoding="utf-8") as f:
            d = json.load(f)
    except Exception:
        continue
    for h in d.get("hits") or []:
        oid = h.get("objectID")
        if not oid: continue
        sid = f"hn:{oid}"
        if sid in seen: continue
        seen.add(sid)
        title = h.get("title") or h.get("story_title") or ""
        body = h.get("comment_text") or h.get("story_text") or ""
        blob = (title + "\n" + body).lower()
        if "orchard" not in blob:
            continue
        tags = h.get("_tags") or []
        story_id = h.get("story_id") or (h.get("objectID") if "story" in tags else "")
        # Default URL: HN item page
        url = f"https://news.ycombinator.com/item?id={oid}"
        if h.get("url"):
            url = h["url"]
        points = h.get("points")
        num_comments = h.get("num_comments")
        rows.append({
            "source_id": sid,
            "platform": "hackernews",
            "url": url,
            "captured_at": captured_at,
            "post_date": h.get("created_at") or "",
            "author": h.get("author") or "",
            "title": flatten(title),
            "body": norm(body),
            "score": points if points is not None else 0,
            "comment_count": num_comments if num_comments is not None else 0,
            "labels_or_tags": "|".join(tags),
            "story_id": story_id or "",
            "points": points if points is not None else "",
            "num_comments": num_comments if num_comments is not None else "",
        })

with open(out, "w", encoding="utf-8", newline="") as f:
    w = csv.DictWriter(f, fieldnames=HDR, quoting=csv.QUOTE_MINIMAL, lineterminator="\n")
    w.writeheader()
    for r in rows:
        w.writerow(r)

print(f"hn: {len(rows)} rows -> {out}", file=sys.stderr)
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
state["sources"]["hackernews"] = {
    "captured_at": captured_at,
    "rows": rows,
    "query": "orchard core | orchardcms | orchardcore (tags=story + tags=comment, Algolia HN)",
}
with open(state_path, "w", encoding="utf-8") as f:
    json.dump(state, f, indent=2, sort_keys=True)
PY

echo "hackernews: done ($ROWS rows)"
