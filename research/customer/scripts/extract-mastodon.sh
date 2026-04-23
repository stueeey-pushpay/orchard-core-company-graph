#!/usr/bin/env bash
# extract-mastodon.sh — best-effort search on mastodon.social for
# Orchard Core mentions into research/customer/raw/mastodon.csv.
# Public /api/v2/search works unauth for hashtag/text/account, but
# for full-text status search most instances require auth; we handle
# the auth-denied case gracefully by emitting a header-only CSV.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="$ROOT/customer/raw/mastodon.csv"
STATE="$ROOT/customer/raw/extraction-state.json"
CAPTURED_AT="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

mkdir -p "$(dirname "$OUT")"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

INSTANCE="mastodon.social"
QUERIES=(
  "orchardcore"
  "orchard cms"
  "orchard core"
)

# Prefer the /api/v1/timelines/tag/{hashtag} endpoint — unauth-friendly for
# hashtag search, and /api/v2/search for free-text (may be denied unauth).
for q in "${QUERIES[@]}"; do
  qenc=$(python3 -c "import urllib.parse,sys;print(urllib.parse.quote_plus(sys.argv[1]))" "$q")
  # /api/v2/search?type=statuses — often requires auth, but try.
  url="https://${INSTANCE}/api/v2/search?q=${qenc}&type=statuses&limit=40&resolve=true"
  file="$TMPDIR/search_${q// /_}.json"
  curl -sS --compressed "$url" -o "$file" || true
  sleep 1
done

# Also try hashtag timelines for the keyword (no spaces) — these are unauth
# friendly.
for tag in orchardcore orchardcms; do
  for page in 1; do
    url="https://${INSTANCE}/api/v1/timelines/tag/${tag}?limit=40"
    file="$TMPDIR/tag_${tag}.json"
    curl -sS --compressed "$url" -o "$file" || true
    sleep 1
  done
done

python3 - "$TMPDIR" "$OUT" "$CAPTURED_AT" "$INSTANCE" <<'PY'
import csv, glob, json, os, sys, re

tmp, out, captured_at, instance = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]

HDR = ["source_id","platform","url","captured_at","post_date","author","title","body","score","comment_count","labels_or_tags","instance","favourites","reblogs","replies"]

HTML_TAGS = re.compile(r"<[^>]+>")
WS = re.compile(r"\s+")

def norm(s):
    if s is None: return ""
    return str(s).replace("\r","").replace("\n","\\n")

def html_to_text(html):
    if not html: return ""
    s = HTML_TAGS.sub(" ", html)
    s = WS.sub(" ", s).strip()
    return s

rows = []
seen = set()

def emit(st):
    if not isinstance(st, dict): return
    sid_id = st.get("id")
    if not sid_id: return
    sid = f"mast:{instance}:{sid_id}"
    if sid in seen: return
    seen.add(sid)
    content_html = st.get("content") or ""
    body = html_to_text(content_html)
    tags = [t.get("name") for t in (st.get("tags") or []) if isinstance(t, dict) and t.get("name")]
    blob = (body + " " + " ".join(tags)).lower()
    if "orchard" not in blob:
        return
    acct = (st.get("account") or {})
    rows.append({
        "source_id": sid,
        "platform": "mastodon",
        "url": st.get("url") or st.get("uri") or "",
        "captured_at": captured_at,
        "post_date": st.get("created_at") or "",
        "author": acct.get("acct") or acct.get("username") or "",
        "title": "",
        "body": norm(body),
        "score": st.get("favourites_count") or 0,
        "comment_count": st.get("replies_count") or 0,
        "labels_or_tags": "|".join(tags),
        "instance": instance,
        "favourites": st.get("favourites_count") or 0,
        "reblogs": st.get("reblogs_count") or 0,
        "replies": st.get("replies_count") or 0,
    })

# /api/v2/search returns { accounts, statuses, hashtags }
for path in sorted(glob.glob(os.path.join(tmp, "search_*.json"))):
    try:
        with open(path, "r", encoding="utf-8") as f:
            d = json.load(f)
    except Exception:
        continue
    for st in d.get("statuses") or []:
        emit(st)

# /api/v1/timelines/tag/{tag} returns a flat array of statuses
for path in sorted(glob.glob(os.path.join(tmp, "tag_*.json"))):
    try:
        with open(path, "r", encoding="utf-8") as f:
            d = json.load(f)
    except Exception:
        continue
    if isinstance(d, list):
        for st in d:
            emit(st)

with open(out, "w", encoding="utf-8", newline="") as f:
    w = csv.DictWriter(f, fieldnames=HDR, quoting=csv.QUOTE_MINIMAL, lineterminator="\n")
    w.writeheader()
    for r in rows:
        w.writerow(r)

print(f"mastodon: {len(rows)} rows -> {out}", file=sys.stderr)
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
state["sources"]["mastodon"] = {
    "captured_at": captured_at,
    "rows": rows,
    "query": "mastodon.social: /api/v2/search (q=orchardcore,orchard cms,orchard core), /api/v1/timelines/tag/{orchardcore,orchardcms}",
}
with open(state_path, "w", encoding="utf-8") as f:
    json.dump(state, f, indent=2, sort_keys=True)
PY

echo "mastodon: done ($ROWS rows)"
