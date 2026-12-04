#!/bin/bash
# usage: start-agent.sh <pr> <label> <worktree> <prompt-file>
# Creates a herdr workspace in <worktree>, starts a Claude agent named pr<pr> and sends it the prompt file.
set -euo pipefail
pr=$1 label=$2 wt=$3 prompt=$4

pane=$(herdr workspace create --cwd "$wt" --label "PR$pr $label merge" --no-focus |
  python3 -c "import json,sys;print(json.load(sys.stdin)['result']['root_pane']['pane_id'])")

# The new pane's shell takes a moment to reach its prompt; until then start fails with agent_pane_busy.
for _ in $(seq 10); do
  out=$(herdr agent start "pr$pr" --kind claude --pane "$pane" --timeout 60000 -- --permission-mode auto 2>&1 || true)
  grep -q agent_pane_busy <<<"$out" || break
  sleep 3
done
grep -q '"agent_started"' <<<"$out" || { echo "$out" >&2; exit 1; }

herdr agent prompt "pr$pr" "Read $prompt and carry it out." >/dev/null
echo "pr$pr started in $pane"
