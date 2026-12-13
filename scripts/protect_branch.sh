#!/usr/bin/env bash
# Apply and verify GitHub branch protection.
#
# Usage:
#   scripts/protect_branch.sh [CHECK ...]
#
#   CHECK  required status check contexts, e.g. "Check" "Test Suite" "Rustfmt"
#
# Environment overrides (defaults are detected from the current checkout):
#   REPO    owner/name            (default: gh repo view)
#   BRANCH  branch to protect     (default: the repository's default branch)
set -euo pipefail

REPO="${REPO:-$(gh repo view --json nameWithOwner --jq .nameWithOwner)}"
BRANCH="${BRANCH:-$(gh repo view --json defaultBranchRef --jq .defaultBranchRef.name)}"
CHECKS=("$@")

api() {
  gh api -H "Accept: application/vnd.github+json" "$@"
}

contexts=""
for check in "${CHECKS[@]}"; do
  contexts+="${contexts:+, }\"${check}\""
done

# Strict checks, admins bound, no reviews/restrictions, no force push or deletion.
api --method PUT "repos/${REPO}/branches/${BRANCH}/protection" --input - >/dev/null <<EOF
{
  "required_status_checks": {
    "strict": true,
    "contexts": [${contexts}]
  },
  "enforce_admins": true,
  "required_pull_request_reviews": null,
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false
}
EOF

api --method POST "repos/${REPO}/branches/${BRANCH}/protection/required_signatures" >/dev/null

printf 'Protected %s@%s\n' "$REPO" "$BRANCH"
api "repos/${REPO}/branches/${BRANCH}/protection" --jq '
  "  required checks: \(if (.required_status_checks.contexts | length) == 0 then "none" else (.required_status_checks.contexts | join(", ")) end) (strict=\(.required_status_checks.strict))",
  "  admins:          \(if .enforce_admins.enabled then "enforced" else "exempt" end)",
  "  force pushes:    \(if .allow_force_pushes.enabled then "allowed" else "blocked" end)",
  "  deletions:       \(if .allow_deletions.enabled then "allowed" else "blocked" end)",
  "  signed commits:  \(if .required_signatures.enabled then "required" else "not required" end)"'
