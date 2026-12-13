#!/bin/sh
# All-in-one threat detection for a machine you own. Read-only: nothing is changed.
#
#   sh threat-detect.sh                 # full check, print the report
#   sh threat-detect.sh --report        # also save threat-report-<timestamp>.txt
#
# It combines the base checks (local-scan.sh), the exposure map (lockdown.sh, dry
# run) and deeper checks: root accounts, SSH policy, cron, failed logins, secrets
# in git history.
#
# What it cannot see: your accounts, your phone, another network, or a zero-day.
# Those are covered by account-lockdown.md and device-audit.md.

set -u
DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPORT=""
[ "${1:-}" = "--report" ] && REPORT="threat-report-$(date +%Y%m%d-%H%M%S).txt"

HIGH=0; MED=0
have() { command -v "$1" >/dev/null 2>&1; }
say()  { printf '\n== %s\n' "$1"; }
high() { printf '  HIGH  %s\n' "$1"; HIGH=$((HIGH+1)); }
med()  { printf '  MED   %s\n' "$1"; MED=$((MED+1)); }
ok()   { printf '  ok    %s\n' "$1"; }
note() { printf '  ..    %s\n' "$1"; }

run_all() {
  printf 'Threat detection — %s on %s\n' "$(date '+%Y-%m-%d %H:%M:%S %Z')" "$(uname -n 2>/dev/null || echo host)"

  # ---------------------------------------------------------- base checks
  say "Base checks (system, updates, ports, firewall, autostart, secrets)"
  if [ -f "$DIR/local-scan.sh" ]; then
    base=$(sh "$DIR/local-scan.sh" 2>&1)
    warns=$(printf '%s\n' "$base" | grep -c '^  WARN')
    printf '%s\n' "$base" | grep '^  WARN' | sed 's/^  WARN  /  MED   /'
    MED=$((MED + warns))
    [ "$warns" -eq 0 ] && ok "base checks clean"
  else
    note "local-scan.sh not found next to this script"
  fi

  # ---------------------------------------------------------- exposure map
  say "Network exposure (which process holds each port)"
  if [ -f "$DIR/lockdown.sh" ]; then
    sh "$DIR/lockdown.sh" 2>&1 | sed -n '/Processes behind those ports/,/^$/p' | grep '^  ' | sed 's/^  /  ..  /'
  fi

  # ---------------------------------------------------------- root accounts
  say "Accounts with root privileges (UID 0)"
  if [ -r /etc/passwd ]; then
    roots=$(awk -F: '$3==0 {print $1}' /etc/passwd | tr '\n' ' ')
    extra=$(awk -F: '$3==0 && $1!="root" {print $1}' /etc/passwd)
    if [ -n "$extra" ]; then high "non-root account(s) with UID 0: $extra"
    else ok "only root has UID 0 ($roots)"; fi
  else
    note "cannot read /etc/passwd"
  fi

  # ---------------------------------------------------------- ssh policy
  say "SSH policy"
  cfg=/etc/ssh/sshd_config
  if [ -r "$cfg" ]; then
    if grep -qiE '^[[:space:]]*PermitRootLogin[[:space:]]+yes' "$cfg"; then
      high "PermitRootLogin yes — root can log in over the network"
    else ok "root login over SSH is not enabled"; fi
    if grep -qiE '^[[:space:]]*PasswordAuthentication[[:space:]]+yes' "$cfg"; then
      med "PasswordAuthentication yes — keys only is stronger"
    else ok "password authentication not enabled"; fi
    if grep -qiE '^[[:space:]]*PermitEmptyPasswords[[:space:]]+yes' "$cfg"; then
      high "PermitEmptyPasswords yes"
    else ok "empty passwords refused"; fi
  else
    note "no readable sshd_config (not a server, or not installed)"
  fi

  # ---------------------------------------------------------- scheduled jobs
  say "Scheduled jobs (review anything you did not create)"
  jobs=""
  have crontab && jobs=$(crontab -l 2>/dev/null | grep -v '^#' | grep -v '^$')
  for d in /etc/cron.d /etc/cron.daily /etc/cron.hourly; do
    [ -d "$d" ] || continue
    n=$(find "$d" -maxdepth 1 -type f 2>/dev/null | wc -l | tr -d ' ')
    [ "$n" -gt 0 ] && jobs="$jobs
$d: $n entr(y/ies)"
  done
  jobs=$(printf '%s\n' "$jobs" | sed '/^[[:space:]]*$/d')
  if [ -n "$jobs" ]; then printf '%s\n' "$jobs" | sed 's/^/  ..  /' | head -15
  else ok "no user or system cron entries found"; fi

  # ---------------------------------------------------------- failed logins
  say "Failed login attempts"
  if have lastb; then
    n=$(lastb 2>/dev/null | wc -l | tr -d ' ')
    if [ "$n" -gt 50 ]; then med "$n failed login records — check for brute force"
    else ok "$n failed login records"; fi
  else
    note "lastb not available (needs root or wtmp/btmp)"
  fi

  # ---------------------------------------------------------- git history
  say "Secrets in git history (this directory)"
  if [ -d .git ] && have git; then
    commits=$(git rev-list --all 2>/dev/null | wc -l | tr -d ' ')
    hits=$(timeout 60 git grep -I -l -E \
      'BEGIN (RSA|OPENSSH|EC|PGP) PRIVATE KEY|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|github_pat_' \
      $(git rev-list --all 2>/dev/null) -- 2>/dev/null | sed 's/^[0-9a-f]*://' | sort -u \
      | grep -v '^docs/security/' | head -5)
    if [ -n "$hits" ]; then high "possible keys in history: $(printf '%s' "$hits" | tr '\n' ' ')"
    else ok "no key patterns across $commits commit(s)"; fi
  else
    note "not a git repository — skipped"
  fi

  # ---------------------------------------------------------- summary
  say "Summary"
  printf '  HIGH %s   MED %s\n' "$HIGH" "$MED"
  if [ "$HIGH" -gt 0 ]; then
    printf '  Act on the HIGH items first: they are direct paths in.\n'
  elif [ "$MED" -gt 0 ]; then
    printf '  No direct entry points found. Work through the MED items.\n'
  else
    printf '  Nothing flagged by these checks. They are shallow by design.\n'
  fi
  printf '  Accounts: account-lockdown.md   Phone: device-audit.md   Close ports: lockdown.sh\n'

  [ "$HIGH" -gt 0 ] && return 1
  return 0
}

tmp=$(mktemp)
run_all > "$tmp" 2>&1
rc=$?
cat "$tmp"
if [ -n "$REPORT" ]; then
  cp "$tmp" "$REPORT" && printf '\nSaved: %s\n' "$REPORT"
fi
rm -f "$tmp"
exit $rc
