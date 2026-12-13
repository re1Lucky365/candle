#!/usr/bin/env bash
set -euo pipefail

OWNER="${GITHUB_OWNER:-re1Lucky365}"
REPOS=("sovereign-global-law-hub" "yt-sponsor-monitor-hub")
OUT_DIR="${OUT_DIR:-./governance-export-$(date -u +%Y%m%dT%H%M%SZ)}"
SIGN_MODE="${SIGN_MODE:-auto}" # auto | ssh | gpg | none
SIGN_KEY="${SIGN_KEY:-}"        # SSH key path/ident or GPG key ID

mkdir -p "$OUT_DIR/snapshots"

INVENTORY_JSONL="$OUT_DIR/governance_records.jsonl"
MANIFEST_FILE="$OUT_DIR/GOVERNANCE_MANIFEST.sha256"
: > "$INVENTORY_JSONL"
: > "$MANIFEST_FILE"

append_record() {
  local repo="$1"
  local category="$2"
  local source="$3"
  local detail="$4"
  python3 - "$OWNER" "$repo" "$category" "$source" "$detail" >> "$INVENTORY_JSONL" <<'PY'
import hashlib, json, sys

owner, repo, category, source, detail = sys.argv[1:]
payload = {
    "owner": owner,
    "repo": repo,
    "category": category,
    "source": source,
    "detail": detail,
}
canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
payload["record_sha256"] = hashlib.sha256(canonical).hexdigest()
print(json.dumps(payload, sort_keys=True))
PY
}

for repo in "${REPOS[@]}"; do
  repo_dir="${REPO_BASE_DIR:-.}/$repo"
  snap_file="$OUT_DIR/snapshots/${repo}_governance.txt"
  : > "$snap_file"

  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    meta_json="$(gh api "repos/$OWNER/$repo" --jq '{owner:.owner.login,license:.license.spdx_id,permissions:.permissions,default_branch:.default_branch}' 2>/dev/null || true)"
    if [[ -n "$meta_json" ]]; then
      printf "API_META %s\n" "$meta_json" >> "$snap_file"
      append_record "$repo" "permissions_and_license" "gh_api:repos/$OWNER/$repo" "$meta_json"
    fi
    keys_json="$(gh repo deploy-key list -R "$OWNER/$repo" --json id,title,readOnly,createdAt 2>/dev/null || true)"
    if [[ -n "$keys_json" && "$keys_json" != "[]" ]]; then
      printf "DEPLOY_KEYS %s\n" "$keys_json" >> "$snap_file"
      append_record "$repo" "master_keys" "gh_api:deploy_keys" "$keys_json"
    fi
  fi

  if [[ -d "$repo_dir" ]]; then
    while IFS= read -r -d '' f; do
      rel="${f#"$repo_dir"/}"
      case "$rel" in
        .git/*|node_modules/*|venv/*|.venv/*|__pycache__/*) continue ;;
      esac
      if [[ "$f" == *.db || "$f" == *.sqlite || "$f" == *.sqlite3 ]]; then
        if command -v sqlite3 >/dev/null 2>&1; then
          while IFS= read -r tbl; do
            case "$tbl" in
              *key*|*badge*|*perm*|*licens*|*owner*|*governance*|*truth_finder*)
                rows="$(sqlite3 -readonly -json "$f" "SELECT * FROM \"$tbl\" LIMIT 500;" 2>/dev/null || true)"
                if [[ -n "$rows" && "$rows" != "[]" ]]; then
                  printf "SQLITE %s.%s %s\n" "$rel" "$tbl" "$rows" >> "$snap_file"
                  append_record "$repo" "sqlite_governance" "$rel:$tbl" "$rows"
                fi
                ;;
            esac
          done < <(sqlite3 -readonly "$f" "SELECT name FROM sqlite_master WHERE type IN ('table','view');" 2>/dev/null || true)
        fi
        continue
      fi

      while IFS= read -r match; do
        [[ -z "$match" ]] && continue
        printf "MATCH %s: %s\n" "$rel" "$match" >> "$snap_file"
        append_record "$repo" "repository_artifact" "$rel" "$match"
      done < <(grep -inE '(master[-_ ]?key|badge|permission|license|spdx|legal[-_ ]?owner|attestation|protected_assets)' "$f" 2>/dev/null | head -n 200 || true)
    done < <(find "$repo_dir" -type f -print0 2>/dev/null)
  fi
done

sort -o "$INVENTORY_JSONL" "$INVENTORY_JSONL"

(
  cd "$OUT_DIR"
  sha256sum governance_records.jsonl snapshots/*.txt > GOVERNANCE_MANIFEST.sha256
)

sig_created="none"
if [[ "$SIGN_MODE" == "auto" || "$SIGN_MODE" == "ssh" ]]; then
  if command -v ssh-keygen >/dev/null 2>&1; then
    key_path="${SIGN_KEY:-${HOME}/.ssh/id_ed25519}"
    if [[ -n "$SIGN_KEY" || -f "$key_path" ]]; then
      ssh-keygen -Y sign -n "governance-manifest" -f "$key_path" "$MANIFEST_FILE"
      sig_created="ssh:${MANIFEST_FILE}.sig"
    fi
  fi
fi

if [[ "$sig_created" == "none" && ( "$SIGN_MODE" == "auto" || "$SIGN_MODE" == "gpg" ) ]]; then
  if command -v gpg >/dev/null 2>&1; then
    if [[ -n "$SIGN_KEY" ]]; then
      gpg --batch --yes --armor --detach-sign -u "$SIGN_KEY" -o "${MANIFEST_FILE}.asc" "$MANIFEST_FILE"
    else
      gpg --batch --yes --armor --detach-sign -o "${MANIFEST_FILE}.asc" "$MANIFEST_FILE"
    fi
    sig_created="gpg:${MANIFEST_FILE}.asc"
  fi
fi

printf "Exported to: %s\nManifest:    %s\nSignature:   %s\n" "$OUT_DIR" "$MANIFEST_FILE" "$sig_created"
