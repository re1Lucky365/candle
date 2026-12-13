#!/usr/bin/env bash
# Clone every repository owned by the authenticated GitHub account.
#
# Usage:
#   scripts/clone_my_repos.sh [DIR] [--include-forks]
#
#   DIR              where to clone (default: ~/github)
#   --include-forks  also clone forks; by default only original repositories
#
# Requires an authenticated gh CLI: `gh auth login`.
set -euo pipefail

DEST="${1:-$HOME/github}"
INCLUDE_FORKS="${2:-}"

mkdir -p "$DEST"

cloned=0
skipped=0
failed=0

while IFS=$'\t' read -r repo is_fork; do
  if [[ "$is_fork" == "true" && "$INCLUDE_FORKS" != "--include-forks" ]]; then
    continue
  fi

  dir="$DEST/${repo#*/}"
  if [[ -d "$dir/.git" ]]; then
    printf 'skip  %s\n' "$repo"
    skipped=$((skipped + 1))
    continue
  fi

  if gh repo clone "$repo" "$dir" -- --quiet; then
    printf 'clone %s\n' "$repo"
    cloned=$((cloned + 1))
  else
    printf 'FAIL  %s\n' "$repo" >&2
    failed=$((failed + 1))
  fi
done < <(gh repo list --affiliation owner --limit 1000 \
  --json nameWithOwner,isFork --jq '.[] | [.nameWithOwner, (.isFork | tostring)] | @tsv')

printf '\n%s -> %s cloned, %s skipped, %s failed\n' \
  "$DEST" "$cloned" "$skipped" "$failed"
[[ "$failed" -eq 0 ]]
