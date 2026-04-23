#!/usr/bin/env bash
# extract-stackoverflow.sh — pulls Stack Overflow questions tagged with
# Orchard CMS variants plus their accepted/top answers into
# research/customer/raw/stackoverflow.csv. Uses Stack Exchange API v2.3
# (unauth: 300 req/day per IP; with has_more pagination). Preserves
# body HTML as returned. Filters rows whose title or body contains
# "orchard" (case-insensitive) — the tag already guarantees this, kept
# defensively.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="$ROOT/customer/raw/stackoverflow.csv"
STATE="$ROOT/customer/raw/extraction-state.json"
CAPTURED_AT="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

mkdir -p "$(dirname "$OUT")"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

TAGS=(
  "orchardcms"
  "orchardcms-1.x"
  "orchardcms-modules"
  "orchardcore"
)

for tag in "${TAGS[@]}"; do
  for page in $(seq 1 20); do
    url="https://api.stackexchange.com/2.3/questions?tagged=${tag}&site=stackoverflow&pagesize=100&page=${page}&order=desc&sort=activity&filter=withbody"
    file="$TMPDIR/q_${tag}_${page}.json"
    if ! curl -sS --compressed "$url" -o "$file"; then
      echo "so: request failed for $url" >&2
      break
    fi
    has_more=$(jq -r '.has_more // false' "$file" 2>/dev/null || echo false)
    items=$(jq -r '.items | length' "$file" 2>/dev/null || echo 0)
    if [[ "$items" == "0" ]]; then break; fi
    if [[ "$has_more" != "true" ]]; then break; fi
    sleep 1
  done
done

# Pull answer bodies for every question with an accepted_answer_id or
# where answer_count > 0. Batch by 100 ids per request.
python3 - "$TMPDIR" <<'PY' > "$TMPDIR/answer_ids.txt"
import glob, json, os, sys
tmp = sys.argv[1]
ids = set()
for path in sorted(glob.glob(os.path.join(tmp, "q_*.json"))):
    try:
        with open(path, "r", encoding="utf-8") as f:
            d = json.load(f)
    except Exception:
        continue
    for q in d.get("items") or []:
        aid = q.get("accepted_answer_id")
        if aid:
            ids.add(str(aid))
# Also include every answer for a question (via /questions/{ids}/answers).
# We'll emit the question ids that have answer_count > 0 for bulk fetch.
for path in sorted(glob.glob(os.path.join(tmp, "q_*.json"))):
    try:
        with open(path, "r", encoding="utf-8") as f:
            d = json.load(f)
    except Exception:
        continue
    for q in d.get("items") or []:
        if (q.get("answer_count") or 0) > 0:
            ids.add("q:" + str(q.get("question_id")))
print("\n".join(sorted(ids)))
PY

# Fetch accepted answers in batches.
ACC_IDS=$(grep -v '^q:' "$TMPDIR/answer_ids.txt" || true)
if [[ -n "$ACC_IDS" ]]; then
  batch=()
  i=0
  while IFS= read -r id; do
    [[ -z "$id" ]] && continue
    batch+=("$id"); i=$((i+1))
    if (( i % 100 == 0 )); then
      joined=$(IFS=';'; echo "${batch[*]}")
      url="https://api.stackexchange.com/2.3/answers/${joined}?site=stackoverflow&pagesize=100&filter=withbody"
      curl -sS --compressed "$url" -o "$TMPDIR/a_batch_${i}.json" || true
      batch=()
      sleep 1
    fi
  done <<< "$ACC_IDS"
  if (( ${#batch[@]} > 0 )); then
    joined=$(IFS=';'; echo "${batch[*]}")
    url="https://api.stackexchange.com/2.3/answers/${joined}?site=stackoverflow&pagesize=100&filter=withbody"
    curl -sS --compressed "$url" -o "$TMPDIR/a_batch_final.json" || true
  fi
fi

# Fetch *all* answers for questions with answer_count > 0 (up to 100 answers per question).
Q_IDS=$(grep '^q:' "$TMPDIR/answer_ids.txt" | sed 's/^q://' || true)
if [[ -n "$Q_IDS" ]]; then
  batch=()
  i=0
  while IFS= read -r id; do
    [[ -z "$id" ]] && continue
    batch+=("$id"); i=$((i+1))
    if (( i % 100 == 0 )); then
      joined=$(IFS=';'; echo "${batch[*]}")
      url="https://api.stackexchange.com/2.3/questions/${joined}/answers?site=stackoverflow&pagesize=100&filter=withbody"
      curl -sS --compressed "$url" -o "$TMPDIR/qa_batch_${i}.json" || true
      batch=()
      sleep 1
    fi
  done <<< "$Q_IDS"
  if (( ${#batch[@]} > 0 )); then
    joined=$(IFS=';'; echo "${batch[*]}")
    url="https://api.stackexchange.com/2.3/questions/${joined}/answers?site=stackoverflow&pagesize=100&filter=withbody"
    curl -sS --compressed "$url" -o "$TMPDIR/qa_batch_final.json" || true
  fi
fi

python3 - "$TMPDIR" "$OUT" "$CAPTURED_AT" <<'PY'
import csv, datetime as dt, glob, json, os, sys

tmp, out, captured_at = sys.argv[1], sys.argv[2], sys.argv[3]

HDR = ["source_id","platform","url","captured_at","post_date","author","title","body","score","comment_count","labels_or_tags","question_id","is_answered","accepted_answer_id","view_count","answer_count"]

def norm(s):
    if s is None: return ""
    return str(s).replace("\r","").replace("\n","\\n")

def flatten(s):
    if s is None: return ""
    return str(s).replace("\r","").replace("\n"," ")

def iso(ts):
    try:
        return dt.datetime.utcfromtimestamp(int(ts)).strftime("%Y-%m-%dT%H:%M:%SZ")
    except Exception:
        return ""

questions = {}  # question_id -> question dict (for joining)
for path in sorted(glob.glob(os.path.join(tmp, "q_*.json"))):
    try:
        with open(path, "r", encoding="utf-8") as f:
            d = json.load(f)
    except Exception:
        continue
    for q in d.get("items") or []:
        qid = q.get("question_id")
        if qid: questions[qid] = q

rows = []
seen = set()

# Emit question rows.
for qid, q in questions.items():
    sid = f"so:{qid}"
    if sid in seen: continue
    seen.add(sid)
    title = q.get("title") or ""
    body = q.get("body") or ""
    blob = (title + "\n" + body).lower()
    if "orchard" not in blob:
        continue
    tags = q.get("tags") or []
    rows.append({
        "source_id": sid,
        "platform": "stackoverflow",
        "url": q.get("link") or f"https://stackoverflow.com/q/{qid}",
        "captured_at": captured_at,
        "post_date": iso(q.get("creation_date") or 0),
        "author": ((q.get("owner") or {}).get("display_name")) or "",
        "title": flatten(title),
        "body": norm(body),
        "score": q.get("score") or 0,
        "comment_count": q.get("comment_count") or 0,
        "labels_or_tags": "|".join(tags),
        "question_id": qid,
        "is_answered": q.get("is_answered"),
        "accepted_answer_id": q.get("accepted_answer_id") or "",
        "view_count": q.get("view_count") or 0,
        "answer_count": q.get("answer_count") or 0,
    })

# Emit answers from both /answers and /questions/{ids}/answers.
for path in sorted(glob.glob(os.path.join(tmp, "a_batch_*.json")) + glob.glob(os.path.join(tmp, "qa_batch_*.json"))):
    try:
        with open(path, "r", encoding="utf-8") as f:
            d = json.load(f)
    except Exception:
        continue
    for a in d.get("items") or []:
        aid = a.get("answer_id")
        qid = a.get("question_id")
        if not aid or not qid: continue
        sid = f"so:{qid}:a{aid}"
        if sid in seen: continue
        seen.add(sid)
        q = questions.get(qid, {})
        title = q.get("title") or ""
        body = a.get("body") or ""
        blob = (title + "\n" + body).lower()
        if "orchard" not in blob:
            continue
        tags = q.get("tags") or []
        rows.append({
            "source_id": sid,
            "platform": "stackoverflow",
            "url": q.get("link") or f"https://stackoverflow.com/a/{aid}",
            "captured_at": captured_at,
            "post_date": iso(a.get("creation_date") or 0),
            "author": ((a.get("owner") or {}).get("display_name")) or "",
            "title": f"Answer to: {title}",
            "body": norm(body),
            "score": a.get("score") or 0,
            "comment_count": a.get("comment_count") or 0,
            "labels_or_tags": "|".join(tags),
            "question_id": qid,
            "is_answered": q.get("is_answered"),
            "accepted_answer_id": q.get("accepted_answer_id") or "",
            "view_count": q.get("view_count") or 0,
            "answer_count": q.get("answer_count") or 0,
        })

with open(out, "w", encoding="utf-8", newline="") as f:
    w = csv.DictWriter(f, fieldnames=HDR, quoting=csv.QUOTE_MINIMAL, lineterminator="\n")
    w.writeheader()
    for r in rows:
        w.writerow(r)

print(f"so: {len(rows)} rows -> {out}", file=sys.stderr)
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
state["sources"]["stackoverflow"] = {
    "captured_at": captured_at,
    "rows": rows,
    "query": "tags: orchardcms, orchardcms-1.x, orchardcms-modules, orchardcore (questions + answers)",
}
with open(state_path, "w", encoding="utf-8") as f:
    json.dump(state, f, indent=2, sort_keys=True)
PY

echo "stackoverflow: done ($ROWS rows)"
