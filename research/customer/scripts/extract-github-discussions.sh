#!/usr/bin/env bash
# extract-github-discussions.sh
# Extract all GitHub Discussions from the Orchard Core repo set
# into research/customer/raw/github-discussions.csv (RFC 4180).
#
# Requirements: gh (authenticated), jq, python3
# Schema columns (in order):
#   source_id,platform,url,captured_at,post_date,author,title,body,score,
#   comment_count,labels_or_tags,repo,number,category,is_answered,answer_chosen_at
#
# Repos without Discussions enabled are recorded as 0 rows in extraction-state.json.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
OUT_DIR="$REPO_ROOT/research/customer/raw"
OUT_CSV="$OUT_DIR/github-discussions.csv"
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

# Header
python3 - "$OUT_CSV" <<'PYEOF'
import csv, sys
with open(sys.argv[1], "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, quoting=csv.QUOTE_MINIMAL, lineterminator="\n")
    w.writerow([
        "source_id","platform","url","captured_at","post_date","author",
        "title","body","score","comment_count","labels_or_tags","repo",
        "number","category","is_answered","answer_chosen_at",
    ])
PYEOF

read -r -d '' GQL <<'GRAPHQL' || true
query($owner: String!, $repo: String!, $after: String) {
  repository(owner: $owner, name: $repo) {
    hasDiscussionsEnabled
    discussions(first: 100, after: $after) {
      pageInfo { hasNextPage endCursor }
      nodes {
        number
        title
        body
        url
        createdAt
        author { login }
        upvoteCount
        comments { totalCount }
        category { name }
        isAnswered
        answerChosenAt
      }
    }
  }
}
GRAPHQL

declare -a STATE_LINES  # "repo rows last_number enabled"

fetch_repo_discussions() {
  local repo="$1"
  local owner="${repo%%/*}"
  local name="${repo##*/}"
  local ndjson="$WORK_DIR/${repo//\//__}.ndjson"
  : > "$ndjson"
  local after="null"
  local has_next="true"
  local enabled="true"
  local page=0
  local attempt=0
  local max_attempts=5

  while [[ "$has_next" == "true" ]]; do
    page=$((page + 1))
    attempt=0
    while : ; do
      attempt=$((attempt + 1))
      local after_arg=()
      if [[ "$after" != "null" && -n "$after" ]]; then
        after_arg=(-F "after=$after")
      fi
      if resp=$(gh api graphql \
          -F owner="$owner" -F repo="$name" \
          ${after_arg[@]+"${after_arg[@]}"} \
          -f query="$GQL" 2>"$WORK_DIR/err"); then
        break
      fi
      if grep -qi "Discussions has not been enabled\|Could not resolve to a Repository\|DISCUSSIONS_NOT_ENABLED" "$WORK_DIR/err" 2>/dev/null; then
        enabled="false"
        resp=""
        break
      fi
      if grep -qi "rate limit\|secondary rate\|abuse" "$WORK_DIR/err" 2>/dev/null; then
        local reset now wait
        reset=$(gh api rate_limit --jq '.resources.graphql.reset' 2>/dev/null || echo "")
        now=$(date +%s)
        wait=60
        if [[ -n "$reset" && "$reset" =~ ^[0-9]+$ ]]; then
          wait=$((reset - now + 5))
          [[ $wait -lt 30 ]] && wait=30
          [[ $wait -gt 3900 ]] && wait=3900
        fi
        echo "  [rate limit] sleeping ${wait}s (attempt $attempt)" >&2
        sleep "$wait"
        continue
      fi
      echo "  [error] $repo page $page attempt $attempt failed; retry 30s" >&2
      cat "$WORK_DIR/err" >&2 || true
      sleep 30
      if [[ $attempt -ge $max_attempts ]]; then
        echo "  [fatal] giving up on $repo discussions page $page" >&2
        resp=""
        has_next="false"
        break
      fi
    done

    if [[ "$enabled" == "false" ]]; then
      break
    fi
    if [[ -z "$resp" ]]; then
      break
    fi

    # Check for "hasDiscussionsEnabled: false" response shape
    local disabled_flag
    disabled_flag=$(printf '%s' "$resp" | jq -r '.data.repository.hasDiscussionsEnabled // empty' 2>/dev/null || echo "")
    if [[ "$disabled_flag" == "false" ]]; then
      enabled="false"
      break
    fi

    # Append nodes as NDJSON
    printf '%s' "$resp" | jq -c '.data.repository.discussions.nodes[]?' >> "$ndjson"

    has_next=$(printf '%s' "$resp" | jq -r '.data.repository.discussions.pageInfo.hasNextPage // false')
    after=$(printf '%s' "$resp" | jq -r '.data.repository.discussions.pageInfo.endCursor // "null"')
  done

  # Rows written
  local count_out
  count_out=$(python3 - "$ndjson" "$OUT_CSV" "$repo" "$CAPTURED_AT" <<'PYEOF'
import csv, json, sys, os
ndjson = sys.argv[1]
out_csv = sys.argv[2]
repo = sys.argv[3]
captured_at = sys.argv[4]
rows = 0
last_number = 0
if os.path.exists(ndjson):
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
            title = (it.get("title") or "").replace("\r", "").replace("\n", " ")
            body = (it.get("body") or "").replace("\r", "").replace("\n", "\\n")
            author = ""
            a = it.get("author")
            if isinstance(a, dict):
                author = a.get("login") or ""
            score = it.get("upvoteCount") or 0
            comments = (it.get("comments") or {}).get("totalCount") or 0
            category = ((it.get("category") or {}).get("name")) or ""
            url = it.get("url") or ""
            created_at = it.get("createdAt") or ""
            is_answered = it.get("isAnswered")
            if is_answered is True:
                is_answered_s = "true"
            elif is_answered is False:
                is_answered_s = "false"
            else:
                is_answered_s = ""
            answer_chosen_at = it.get("answerChosenAt") or ""
            source_id = f"gh-discussion:{repo}#{number}"
            w.writerow([
                source_id, "github-discussion", url, captured_at, created_at, author,
                title, body, score, comments, category, repo, number, category,
                is_answered_s, answer_chosen_at,
            ])
            rows += 1
            if isinstance(number, int) and number > last_number:
                last_number = number
print(f"{rows} {last_number}")
PYEOF
)
  local rows=${count_out% *}
  local last=${count_out#* }
  STATE_LINES+=("$repo $rows $last $enabled")
  echo "  $repo: $rows discussions (enabled=$enabled)"
}

for repo in "${REPOS[@]}"; do
  echo ">> fetching discussions for $repo"
  fetch_repo_discussions "$repo"
done

# Update extraction-state.json for the github-discussions section
python3 - "$STATE_JSON" "$CAPTURED_AT" "${STATE_LINES[@]}" <<'PYEOF'
import json, os, sys
state_path = sys.argv[1]
captured_at = sys.argv[2]
entries = sys.argv[3:]
if os.path.exists(state_path):
    with open(state_path, "r", encoding="utf-8") as f:
        try: state = json.load(f)
        except Exception: state = {}
else:
    state = {}
state.setdefault("sources", {})
section = {"captured_at": captured_at, "per_repo": {}}
for e in entries:
    parts = e.split()
    if len(parts) < 4: continue
    repo, rows, last, enabled = parts[0], int(parts[1]), int(parts[2]), parts[3]
    section["per_repo"][repo] = {
        "rows": rows,
        "last_discussion_number": last,
        "discussions_enabled": (enabled == "true"),
    }
state["sources"]["github-discussions"] = section
with open(state_path, "w", encoding="utf-8") as f:
    json.dump(state, f, indent=2, ensure_ascii=False)
    f.write("\n")
PYEOF

echo "done. output: $OUT_CSV"
