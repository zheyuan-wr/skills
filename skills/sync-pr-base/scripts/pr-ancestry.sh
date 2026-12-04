#!/bin/bash
# usage: pr-ancestry.sh [branch]
# Prints the branch, then the destination of its open PR, then that branch's PR destination, and so on.
# The last line is the first branch with no open PR (usually main).
set -euo pipefail
b=${1:-$(git branch --show-current)}
[ -n "$b" ] || { echo "detached HEAD: pass the branch name" >&2; exit 1; }
echo "$b"
# Bounded so a PR cycle cannot loop forever.
for _ in $(seq 20); do
  if git remote get-url origin | grep -q bitbucket; then
    d=$(twg -o json --output-summary none bb prs query --source "$b" 2>/dev/null |
      python3 -c "import json,sys;d=json.load(sys.stdin);print(d[0]['destination']['branch']['name'] if d else '')")
  else
    d=$(gh pr list --head "$b" --json baseRefName -q '.[0].baseRefName')
  fi
  [ -n "$d" ] || break
  echo "$d"
  b=$d
done
