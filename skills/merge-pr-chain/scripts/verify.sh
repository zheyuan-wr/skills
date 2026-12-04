#!/bin/bash
# usage: verify.sh <source> <destination>
# Prints the source tip, how far it is behind the destination, and whether merging it into the destination conflicts.
set -euo pipefail
src=origin/$1 dst=origin/$2
git fetch -q origin
git log --oneline -1 "$src"
echo "behind $(git rev-list --count "$src..$dst")"
if git merge-tree --write-tree "$src" "$dst" >/dev/null; then echo NO_CONFLICT; else echo CONFLICT; fi
