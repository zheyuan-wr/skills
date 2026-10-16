#!/usr/bin/env bash
# Lists local branches with work not yet in main, and the files each one changed.
set -euo pipefail

main=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null || echo main)
current=$(git branch --show-current)

git for-each-ref --sort=-committerdate --format='%(refname:short)' refs/heads | while read -r b; do
  [[ "$b" == "${main#origin/}" ]] && continue
  git merge-base --is-ancestor "$b" "$main" && continue

  fork=$(git merge-base "$main" "$b")
  if [[ "$b" == "$current" ]]; then
    relation="current"
  elif git merge-base --is-ancestor "$b" HEAD; then
    relation="ancestor of HEAD"
  else
    relation="not in HEAD"
  fi
  echo "== $b ($relation, forked from main at ${fork:0:8}, last commit $(git log -1 --format=%cr "$b"))"
  git log --oneline "$main..$b" | head -20 | sed 's/^/   /'
  git diff --stat=200 "$fork" "$b" | sed 's/^/   /'
  echo
done
