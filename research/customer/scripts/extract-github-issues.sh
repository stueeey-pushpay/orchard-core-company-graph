#!/usr/bin/env bash
# extract-github-issues.sh
# Extract all issues (open + closed, no PRs) from the Orchard Core repo set
# into research/customer/raw/github-issues.csv (RFC 4180).
#
# Requirements: gh (authenticated), jq, python3
# Schema columns (in order):
#   source_id,platform,url,captured_at,post_date,author,title,body,score,
#   comment_count,labels_or_tags,repo,number,state,closed_at,milestone,
#   reactions_plus1,reactions_minus1,reactions_heart,reactions_hooray,
#   reactions_confused,reactions_rocket,reactions_eyes,reactions_laugh
#
# Output:
#   research/customer/raw/github-issues.csv
#   research/customer/raw/extraction-state.json (per-repo row counts + captured_at)
#
# Idempotency: this script rewrites the CSV in full; state file is updated in place.

set -euo pipefail

# Resolve repo root (two levels above this script: scripts/ -> customer/ -> research/ -> repo root)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
OUT_DIR="$REPO_ROOT/research/customer/raw"
OUT_CSV="$OUT_DIR/github-issues.csv"
STATE_JSON="$OUT_DIR/extraction-state.json"
mkdir -p "$OUT_DIR"

CAPTURED_AT="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

REPOS=(
  orchardcms/OrchardCore
  orchardcms/OrchardCore.Commerce
  orchardcms/OrchardCore.Commerce.Translations
  orchardcms/OrchardCore.Extensions
  orchardcms/OrchardCore.Samples
  orchardcms/OrchardCore.Translations
  orchardcms/OrchardCore.Website
  orchardcms/OrchardDoc
  orchardcms/TryOrchardCore
  orchardcms/modules
  orchardcms/themes
  orchardcorecontrib/OrchardCoreContrib
  orchardcorecontrib/OrchardCoreContrib.Modules
  orchardcorecontrib/OrchardCoreContrib.PoExtractor
  orchardcorecontrib/OrchardCoreContrib.Samples
  orchardcorecontrib/OrchardCoreContrib.Testing
  orchardcorecontrib/OrchardCoreContrib.Themes
  orchardcorecontrib/OrchardCoreContrib.Translations
)

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

# Write CSV header
python3 - "$OUT_CSV" <<'PYEOF'
import csv, sys
out = sys.argv[1]
with open(out, "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, quoting=csv.QUOTE_MINIMAL, lineterminator="\n")
    w.writerow([
        "source_id","platform","url","captured_at","post_date","author",
        "title","body","score","comment_count","labels_or_tags","repo",
        "number","state","closed_at","milestone",
        "reactions_plus1","reactions_minus1","reactions_heart","reactions_hooray",
        "reactions_confused","reactions_rocket","reactions_eyes","reactions_laugh",
    ])
PYEOF

# Track per-repo state
declare -a STATE_LINES

fetch_repo_issues() {
  local repo="$1"
  local ndjson="$WORK_DIR/${repo//\//__}.ndjson"
  : > "$ndjson"

  # Paginate via gh api with --paginate; request reactions preview
  # State=all includes open + closed. We filter out PRs with jq (pull_request key).
  # Use per_page=100 for efficiency.
  local attempt=0
  local max_attempts=5
  while : ; do
    attempt=$((attempt + 1))
    if gh api -H "Accept: application/vnd.github+json" \
         --paginate \
         "repos/$repo/issues?state=all&per_page=100&sort=created&direction=asc" \
         > "$ndjson.tmp" 2>"$ndjson.err"; then
      mv "$ndjson.tmp" "$ndjson.raw"
      break
    fi
    # If rate limited, sleep to reset, else fail after retries
    if grep -qi "rate limit\|secondary rate" "$ndjson.err" 2>/dev/null; then
      local reset
      reset=$(gh api rate_limit --jq '.resources.core.reset' 2>/dev/null || echo "")
      local now=$(date +%s)
      local wait=60
      if [[ -n "$reset" && "$reset" =~ ^[0-9]+$ ]]; then
        wait=$((reset - now + 5))
        [[ $wait -lt 30 ]] && wait=30
        [[ $wait -gt 3900 ]] && wait=3900
      fi
      echo "  [rate limit] sleeping ${wait}s before retry ($attempt/$max_attempts)" >&2
      sleep "$wait"
      continue
    fi
    echo "  [error] $repo attempt $attempt failed; retrying in 30s" >&2
    cat "$ndjson.err" >&2 || true
    sleep 30
    if [[ $attempt -ge $max_attempts ]]; then
      echo "  [fatal] giving up on $repo issues" >&2
      echo "[]" > "$ndjson.raw"
      break
    fi
  done

  # gh --paginate concatenates pages. For array endpoints it outputs one JSON array
  # per page separated by newlines; use jq -s then flatten.
  python3 - "$ndjson.raw" "$repo" > "$ndjson" <<'PYEOF'
import json, sys
from pathlib import Path
path = Path(sys.argv[1])
repo = sys.argv[2]
text = path.read_text() if path.exists() else "[]"
# gh --paginate may output multiple JSON arrays concatenated; split by top-level array boundaries.
decoder = json.JSONDecoder()
idx = 0
total = 0
out_path = path.parent / (path.stem + ".ndjson.out")
# We'll emit the already-filtered NDJSON to stdout (captured by bash redirect).
while idx < len(text):
    # skip whitespace
    while idx < len(text) and text[idx] in " \t\r\n":
        idx += 1
    if idx >= len(text):
        break
    try:
        obj, end = decoder.raw_decode(text, idx)
    except json.JSONDecodeError:
        break
    idx = end
    if isinstance(obj, list):
        for item in obj:
            if not isinstance(item, dict):
                continue
            if item.get("pull_request"):
                continue  # skip PRs
            print(json.dumps(item, ensure_ascii=False))
            total += 1
    elif isinstance(obj, dict):
        if not obj.get("pull_request"):
            print(json.dumps(obj, ensure_ascii=False))
            total += 1
PYEOF
  rm -f "$ndjson.raw" "$ndjson.err" "$ndjson.tmp"

  # Append rows to CSV and count
  local count
  count=$(python3 - "$ndjson" "$OUT_CSV" "$repo" "$CAPTURED_AT" <<'PYEOF'
import csv, json, sys
ndjson = sys.argv[1]
out_csv = sys.argv[2]
repo = sys.argv[3]
captured_at = sys.argv[4]
rows = 0
last_number = 0
with open(ndjson, "r", encoding="utf-8") as fin, open(out_csv, "a", newline="", encoding="utf-8") as fout:
    w = csv.writer(fout, quoting=csv.QUOTE_MINIMAL, lineterminator="\n")
    for line in fin:
        line = line.strip()
        if not line:
            continue
        it = json.loads(line)
        number = it.get("number")
        if number is None:
            continue
        title = it.get("title") or ""
        body = it.get("body") or ""
        # Collapse newlines for single-row storage, strip \r
        body = body.replace("\r", "").replace("\n", "\\n")
        title = title.replace("\r", "").replace("\n", " ")
        user = (it.get("user") or {}) or {}
        author = user.get("login") or ""
        state = it.get("state") or ""
        closed_at = it.get("closed_at") or ""
        created_at = it.get("created_at") or ""
        url = it.get("html_url") or ""
        comment_count = it.get("comments") or 0
        milestone = ""
        ms = it.get("milestone")
        if ms and isinstance(ms, dict):
            milestone = ms.get("title") or ""
        labels = it.get("labels") or []
        label_names = []
        for L in labels:
            if isinstance(L, dict):
                n = L.get("name")
                if n: label_names.append(n)
            elif isinstance(L, str):
                label_names.append(L)
        labels_joined = "|".join(label_names)
        r = it.get("reactions") or {}
        plus1 = r.get("+1", 0)
        minus1 = r.get("-1", 0)
        heart = r.get("heart", 0)
        hooray = r.get("hooray", 0)
        confused = r.get("confused", 0)
        rocket = r.get("rocket", 0)
        eyes = r.get("eyes", 0)
        laugh = r.get("laugh", 0)
        score = plus1
        source_id = f"gh-issue:{repo}#{number}"
        w.writerow([
            source_id, "github-issue", url, captured_at, created_at, author,
            title, body, score, comment_count, labels_joined, repo, number,
            state, closed_at, milestone,
            plus1, minus1, heart, hooray, confused, rocket, eyes, laugh,
        ])
        rows += 1
        if isinstance(number, int) and number > last_number:
            last_number = number
print(f"{rows} {last_number}")
PYEOF
)
  local rows=${count% *}
  local last=${count#* }
  STATE_LINES+=("$repo $rows $last")
  echo "  $repo: $rows issues"
}

for repo in "${REPOS[@]}"; do
  echo ">> fetching issues for $repo"
  fetch_repo_issues "$repo"
done

# Write / update extraction-state.json for the github-issues section
python3 - "$STATE_JSON" "$CAPTURED_AT" "${STATE_LINES[@]}" <<'PYEOF'
import json, os, sys
state_path = sys.argv[1]
captured_at = sys.argv[2]
entries = sys.argv[3:]
if os.path.exists(state_path):
    with open(state_path, "r", encoding="utf-8") as f:
        try:
            state = json.load(f)
        except Exception:
            state = {}
else:
    state = {}
state.setdefault("sources", {})
section = {"captured_at": captured_at, "per_repo": {}}
for e in entries:
    parts = e.split()
    if len(parts) < 3:
        continue
    repo, rows, last = parts[0], int(parts[1]), int(parts[2])
    section["per_repo"][repo] = {"rows": rows, "last_issue_number": last}
state["sources"]["github-issues"] = section
with open(state_path, "w", encoding="utf-8") as f:
    json.dump(state, f, indent=2, ensure_ascii=False)
    f.write("\n")
PYEOF

echo "done. output: $OUT_CSV"
