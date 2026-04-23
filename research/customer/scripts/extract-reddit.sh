#!/usr/bin/env bash
# extract-reddit.sh — pulls Reddit posts + comments mentioning Orchard Core
# into research/customer/raw/reddit.csv. Public JSON search API, no auth.
# Filters rows whose title or body contains "orchard" (case-insensitive).
# Paginates via `after=`; politely sleeps between requests (~60 req/min limit).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="$ROOT/customer/raw/reddit.csv"
STATE="$ROOT/customer/raw/extraction-state.json"
UA="Mozilla/5.0 (orchard-core-feedback-research)"
CAPTURED_AT="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

mkdir -p "$(dirname "$OUT")"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

QUERIES=(
  "orchard core"
  "orchardcms"
  "orchardcore"
)

# Fetch for each query, both listings (posts) and comments endpoint.
# Reddit's public search.json returns posts; to get standalone comments we
# also search via t=comment by using /search.json?q=...&type=comment (not
# all clients honor; when missing we skip gracefully).
for q in "${QUERIES[@]}"; do
  qenc=$(python3 -c "import urllib.parse,sys;print(urllib.parse.quote_plus(sys.argv[1]))" "$q")

  # Posts
  after=""
  for page in $(seq 1 10); do
    url="https://www.reddit.com/search.json?q=${qenc}&limit=100&sort=new&type=link"
    if [[ -n "$after" ]]; then url="${url}&after=${after}"; fi
    file="$TMPDIR/posts_${q// /_}_${page}.json"
    if ! curl -sS -A "$UA" "$url" -o "$file"; then
      echo "reddit: request failed for $url" >&2
      break
    fi
    after=$(jq -r '.data.after // empty' "$file" 2>/dev/null || true)
    count=$(jq -r '.data.children | length' "$file" 2>/dev/null || echo 0)
    if [[ "$count" == "0" || -z "$count" ]]; then break; fi
    if [[ -z "$after" ]]; then break; fi
    sleep 2
  done

done

# Reddit's public search doesn't honor type=comment for unauthenticated
# clients (it still returns t3 posts). Instead, walk per-post comment
# threads for the posts we captured above — this yields real t1 comments.
# We also scan the orchard-specific subreddits directly.
for sr in orchardcms orchardcore; do
  url="https://www.reddit.com/r/${sr}/comments.json?limit=100&sort=new"
  file="$TMPDIR/subcomments_${sr}.json"
  curl -sS -A "$UA" "$url" -o "$file" || true
  sleep 2
done

# For each captured post permalink, fetch its comment tree (limit=100 top-level).
python3 - "$TMPDIR" <<'PY' > "$TMPDIR/permalinks.txt"
import glob, json, os, sys
tmp = sys.argv[1]
seen=set()
for path in sorted(glob.glob(os.path.join(tmp, "posts_*.json"))):
    try:
        with open(path,'r',encoding='utf-8') as f: d=json.load(f)
    except Exception: continue
    for c in (d.get('data') or {}).get('children') or []:
        if c.get('kind') != 't3': continue
        dd=c.get('data') or {}
        link=(dd.get('title','') + '\n' + (dd.get('selftext') or '')).lower()
        if 'orchard' not in link: continue
        perm=dd.get('permalink')
        if perm and perm not in seen:
            seen.add(perm); print(perm)
PY

# Fetch each permalink's comments (up to 300 posts to bound time).
i=0
while IFS= read -r perm; do
  [[ -z "$perm" ]] && continue
  i=$((i+1))
  if (( i > 300 )); then break; fi
  url="https://www.reddit.com${perm}.json?limit=200"
  file="$TMPDIR/thread_$(printf '%04d' "$i").json"
  curl -sS -A "$UA" "$url" -o "$file" || true
  sleep 1
done < "$TMPDIR/permalinks.txt"

# Normalize into CSV via python.
python3 - "$TMPDIR" "$OUT" "$CAPTURED_AT" <<'PY'
import csv, glob, json, os, sys, re
tmp, out, captured_at = sys.argv[1], sys.argv[2], sys.argv[3]

HDR = ["source_id","platform","url","captured_at","post_date","author","title","body","score","comment_count","labels_or_tags","subreddit","post_type","parent_id"]

def norm_body(s):
    if s is None: return ""
    s = s.replace("\r", "")
    s = s.replace("\n", "\\n")
    return s

def iso_from_utc(ts):
    try:
        import datetime as dt
        return dt.datetime.utcfromtimestamp(int(ts)).strftime("%Y-%m-%dT%H:%M:%SZ")
    except Exception:
        return ""

seen = set()
rows = []

def emit(kind, d, thread_title=""):
    name = d.get("name") or ""
    if not name or name in seen: return
    seen.add(name)
    if kind == "t3":
        title = (d.get("title") or "").replace("\r","").replace("\n"," ")
        body = d.get("selftext") or ""
        post_type = "post"
        parent_id = ""
        comments = d.get("num_comments") or 0
    elif kind == "t1":
        title = (thread_title or (d.get("link_title") or "")).replace("\r","").replace("\n"," ")
        body = d.get("body") or ""
        post_type = "comment"
        parent_id = d.get("parent_id") or ""
        comments = 0
    else:
        return
    url_ = "https://www.reddit.com" + (d.get("permalink") or "")
    score = d.get("score") or 0
    blob = (title + "\n" + body).lower()
    if "orchard" not in blob:
        return
    rows.append({
        "source_id": f"reddit:{name}",
        "platform": "reddit",
        "url": url_,
        "captured_at": captured_at,
        "post_date": iso_from_utc(d.get("created_utc") or 0),
        "author": d.get("author") or "",
        "title": title,
        "body": norm_body(body),
        "score": score,
        "comment_count": comments,
        "labels_or_tags": d.get("subreddit") or "",
        "subreddit": d.get("subreddit") or "",
        "post_type": post_type,
        "parent_id": parent_id,
    })

def walk_listing(listing, thread_title=""):
    if not isinstance(listing, dict): return
    for c in (listing.get("data") or {}).get("children") or []:
        kind = c.get("kind")
        d = c.get("data") or {}
        if kind in ("t1", "t3"):
            emit(kind, d, thread_title=thread_title)
            # Recurse into any nested replies
            replies = d.get("replies")
            if isinstance(replies, dict):
                walk_listing(replies, thread_title=thread_title)

# Thread files (r/<sub>/comments/<id>.json) are arrays: [post_listing, comment_listing]
# Search/sub-listing files are single listing objects.
for path in sorted(glob.glob(os.path.join(tmp, "*.json"))):
    try:
        with open(path, "r", encoding="utf-8") as f:
            data = json.load(f)
    except Exception:
        continue
    basename = os.path.basename(path)
    if basename.startswith("thread_") and isinstance(data, list):
        # First listing is the post, second is the comments tree.
        thread_title = ""
        if data and isinstance(data[0], dict):
            post_ch = (data[0].get("data") or {}).get("children") or []
            if post_ch and isinstance(post_ch[0], dict):
                post_d = post_ch[0].get("data") or {}
                thread_title = post_d.get("title") or ""
        for listing in data:
            walk_listing(listing, thread_title=thread_title)
    else:
        walk_listing(data)

with open(out, "w", encoding="utf-8", newline="") as f:
    w = csv.DictWriter(f, fieldnames=HDR, quoting=csv.QUOTE_MINIMAL, lineterminator="\n")
    w.writeheader()
    for r in rows:
        w.writerow(r)

print(f"reddit: {len(rows)} rows -> {out}", file=sys.stderr)
PY

# Update state JSON.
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
state["sources"]["reddit"] = {
    "captured_at": captured_at,
    "rows": rows,
    "query": "orchard core | orchardcms | orchardcore (posts + comments, search.json)",
}
with open(state_path, "w", encoding="utf-8") as f:
    json.dump(state, f, indent=2, sort_keys=True)
PY

echo "reddit: done ($ROWS rows)"
