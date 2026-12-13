#!/usr/bin/env bash
# Copy this repository — every commit and every branch, with the old origin
# dropped — into a new GitHub repository, then clone it next to this checkout.
#
# Usage:
#   scripts/create_clean_repo.sh [NAME] [--public]
#
#   NAME      new repository name (default: adpBetty)
#   --public  create a public repository (default: private)
#
# Requires an authenticated gh CLI: `gh auth login` (it also configures git
# credentials, which the push and clone below use).
set -euo pipefail

NAME="${1:-adpBetty}"
VISIBILITY="${2:-}"
[[ "$VISIBILITY" == "--public" ]] || VISIBILITY="--private"

SOURCE_URL="$(git remote get-url origin)"
SOURCE_DIR="$(git rev-parse --show-toplevel)"
TARGET="$(gh api user --jq .login)/$NAME"
CLONE_DIR="$(dirname "$SOURCE_DIR")/$NAME"
MIRROR="$(mktemp -d)/$NAME.git"
trap 'rm -rf "$(dirname "$MIRROR")"' EXIT

if gh repo view "$TARGET" >/dev/null 2>&1; then
  printf 'Repository %s already exists; nothing changed.\n' "$TARGET" >&2
  exit 1
fi

# Full history and every branch (heads and tags only), without the old origin.
git clone --quiet --bare "$SOURCE_URL" "$MIRROR"
git -C "$MIRROR" remote remove origin

gh repo create "$TARGET" "$VISIBILITY" >/dev/null
git -C "$MIRROR" push --quiet --mirror "https://github.com/$TARGET.git"
gh api --method PATCH "repos/$TARGET" \
  -f "default_branch=$(git -C "$MIRROR" symbolic-ref --short HEAD)" >/dev/null

git clone --quiet "https://github.com/$TARGET.git" "$CLONE_DIR"

printf '\n%s -> %s\n' "$TARGET" "$CLONE_DIR"
printf '  branches: %s\n  commits:  %s\n' \
  "$(git -C "$CLONE_DIR" for-each-ref --format='%(refname)' refs/remotes/origin | grep -vc 'origin/HEAD$')" \
  "$(git -C "$CLONE_DIR" rev-list --all --count)"
