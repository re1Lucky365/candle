#!/bin/sh
# Local security self-check. Read-only: it inspects and reports, changes nothing.
# Run it on a machine you own:  sh docs/security/local-scan.sh
#
# It cannot see inside your accounts, your phone, or another network. Those need
# the manual checks in device-audit.md and account-hardening.md.

set -u
FAIL=0

say() { printf '\n== %s\n' "$1"; }
ok()  { printf '  ok    %s\n' "$1"; }
warn(){ printf '  WARN  %s\n' "$1"; FAIL=$((FAIL+1)); }
have(){ command -v "$1" >/dev/null 2>&1; }

OS=$(uname -s)

say "System"
printf '  %s %s (%s)\n' "$OS" "$(uname -r)" "$(uname -m)"

# ---------------------------------------------------------------- updates
say "Pending security updates"
if have apt; then
  n=$(apt-get -s upgrade 2>/dev/null | grep -c '^Inst')
  [ "$n" -gt 0 ] && warn "$n package(s) upgradable — run: sudo apt upgrade" || ok "no pending upgrades"
elif have dnf; then
  n=$(dnf -q check-update 2>/dev/null | grep -c '^[a-z]')
  [ "$n" -gt 0 ] && warn "$n package(s) upgradable — run: sudo dnf upgrade" || ok "no pending upgrades"
elif have brew; then
  n=$(brew outdated --quiet 2>/dev/null | wc -l | tr -d ' ')
  [ "$n" -gt 0 ] && warn "$n formula(e) outdated — run: brew upgrade" || ok "no pending upgrades"
else
  ok "no known package manager — check updates in System Settings"
fi

# ---------------------------------------------------------------- listening
say "Services listening on the network"
if have ss; then
  listeners=$(ss -tulnH 2>/dev/null | awk '{print $1, $5}' | sort -u | awk '
    $2 ~ /^(127\.0\.0\.1|\[::1\]|::1|localhost)/ {print "  ok    " $1 " " $2 " (local only)"; next}
    {print "  WARN  " $1 " " $2 " listens on all interfaces"}')
  printf '%s\n' "$listeners"
  FAIL=$((FAIL + $(printf '%s\n' "$listeners" | grep -c '^  WARN')))
elif have lsof; then
  lsof -nP -iTCP -sTCP:LISTEN 2>/dev/null | awk 'NR>1{print "  ", $1, $9}' | sort -u
else
  ok "no ss/lsof — inspect open ports manually"
fi

# ---------------------------------------------------------------- firewall
say "Firewall"
if [ "$OS" = "Linux" ]; then
  if have ufw; then
    ufw status 2>/dev/null | grep -qi active && ok "ufw active" || warn "ufw installed but inactive"
  elif have firewall-cmd; then
    firewall-cmd --state 2>/dev/null | grep -q running && ok "firewalld running" || warn "firewalld not running"
  elif have nft; then
    n=$(nft list ruleset 2>/dev/null | wc -l | tr -d ' ')
    [ "$n" -gt 0 ] && ok "nftables rules present" || warn "no nftables rules"
  else
    warn "no firewall tool found"
  fi
else
  /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate 2>/dev/null \
    | grep -qi enabled && ok "application firewall enabled" || warn "application firewall may be off"
fi

# ---------------------------------------------------------------- autostart
say "Autostart entries (review anything you did not install)"
for d in "$HOME/.config/autostart" /etc/xdg/autostart \
         "$HOME/Library/LaunchAgents" /Library/LaunchAgents /Library/LaunchDaemons; do
  [ -d "$d" ] || continue
  find "$d" -maxdepth 1 -type f 2>/dev/null | sed 's/^/  /' | head -20
done

# ---------------------------------------------------------------- remote access
say "Remote-access tools installed"
found=0
for t in teamviewer anydesk rustdesk vncserver x11vnc openssh-server; do
  have "$t" && { warn "$t is installed"; found=1; }
done
[ "$found" -eq 0 ] && ok "none of the common remote-access tools found"

# ---------------------------------------------------------------- deps
say "Dependency audit"
if [ -f Cargo.toml ]; then
  if ! have cargo; then ok "Cargo.toml found, cargo not installed — cannot audit here"
  elif have cargo-audit; then cargo audit 2>&1 | tail -5
  else warn "cargo-audit missing — install: cargo install cargo-audit"; fi
fi
if [ -f package.json ]; then
  if have npm; then npm audit --omit=dev 2>&1 | tail -5
  else ok "package.json found, npm not installed — cannot audit here"; fi
fi
if [ -f requirements.txt ]; then
  if have pip-audit; then pip-audit -r requirements.txt 2>&1 | tail -5
  else ok "requirements.txt found, pip-audit not installed — pip install pip-audit"; fi
fi
[ -f Cargo.toml ] || [ -f package.json ] || [ -f requirements.txt ] || \
  ok "no manifest in this directory — run from a project root to audit dependencies"

# ---------------------------------------------------------------- secrets
say "Secrets committed to this directory"
if have rg; then
  hits=$(rg -l --hidden -g '!.git' -g '!target' -g '!node_modules' -g '!local-scan.sh' \
    -e 'BEGIN (RSA|OPENSSH|EC|PGP) PRIVATE KEY' \
    -e 'AKIA[0-9A-Z]{16}' -e 'ghp_[A-Za-z0-9]{36}' -e 'github_pat_' \
    -e 'sk-[A-Za-z0-9]{32,}' . 2>/dev/null)
  [ -n "$hits" ] && warn "possible secrets in: $hits" || ok "no key patterns found"
else
  ok "ripgrep not installed — run gitleaks for a full secret scan"
fi

# ---------------------------------------------------------------- disk
say "Disk encryption"
if [ "$OS" = "Linux" ]; then
  lsblk -o NAME,TYPE,FSTYPE 2>/dev/null | grep -qi crypt && ok "LUKS volume present" \
    || warn "no LUKS volume detected — check whether the disk is encrypted"
else
  fdesetup status 2>/dev/null | grep -qi "FileVault is On" && ok "FileVault on" || warn "FileVault off"
fi

say "Result"
if [ "$FAIL" -eq 0 ]; then
  echo "  No issues flagged by these checks. They are shallow: they cannot see"
  echo "  spyware, a compromised account, or a zero-day."
else
  echo "  $FAIL item(s) flagged above. Fix those first, then re-run."
fi
echo "  Manual steps still required: docs/security/device-audit.md and account-hardening.md"
