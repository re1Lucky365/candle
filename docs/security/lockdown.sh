#!/bin/sh
# Close inbound network access on a machine you own.
#
#   sh lockdown.sh            # dry run — prints the plan, changes nothing
#   sh lockdown.sh --apply    # enable a default-deny inbound firewall
#
# It never kills a process, so it cannot break a service mid-session. It refuses
# to block SSH while you are connected over SSH.
#
# A firewall closes ports from the network. It does not remove the software, and
# it does not patch anything. Remove what you don't need and update the rest.

set -u
APPLY=0
[ "${1:-}" = "--apply" ] && APPLY=1

OS=$(uname -s)
have() { command -v "$1" >/dev/null 2>&1; }

say() { printf '\n== %s\n' "$1"; }
run() {
  if [ "$APPLY" -eq 1 ]; then
    printf '  + %s\n' "$*"
    "$@" || printf '    (failed — check permissions / run with sudo)\n'
  else
    printf '  would run: %s\n' "$*"
  fi
}

[ "$APPLY" -eq 1 ] || printf 'DRY RUN — nothing is changed. Re-run with --apply to act.\n'

# ------------------------------------------------------------ what is exposed
say "Currently reachable from the network"
if have ss; then
  ss -tulnH 2>/dev/null | awk '$5 !~ /^(127\.|\[::1\]|::1)/ {print "  " $1 " " $5}' | sort -u
elif have lsof; then
  lsof -nP -iTCP -sTCP:LISTEN 2>/dev/null | awk 'NR>1 {print "  " $1 " " $9}' | sort -u
else
  echo "  (no ss/lsof — inspect ports manually)"
fi

say "Processes behind those ports"
if have ss; then
  ss -tulnpH 2>/dev/null | awk '$5 !~ /^(127\.|\[::1\]|::1)/ {print "  " $1 " " $5 "  " $7}' | sort -u | head -20
fi
echo "  Anything you did not start yourself is the first thing to investigate."

# ------------------------------------------------------------ ssh safety
say "SSH"
if [ -n "${SSH_CONNECTION:-}" ]; then
  echo "  You are connected over SSH. Port 22 will be allowed, or this session dies."
  KEEP_SSH=1
else
  echo "  No active SSH session detected."
  KEEP_SSH=0
fi

# ------------------------------------------------------------ firewall
say "Firewall (default deny inbound, allow outbound)"
if [ "$OS" = "Linux" ]; then
  if have ufw; then
    run ufw default deny incoming
    run ufw default allow outgoing
    [ "$KEEP_SSH" -eq 1 ] && run ufw allow 22/tcp
    run ufw --force enable
  elif have firewall-cmd; then
    run firewall-cmd --permanent --set-default-zone=drop
    [ "$KEEP_SSH" -eq 1 ] && run firewall-cmd --permanent --add-service=ssh
    run firewall-cmd --reload
  elif have nft; then
    echo "  nftables is present. Rules are distribution-specific; add a default-deny"
    echo "  inbound chain in /etc/nftables.conf, then: nft -f /etc/nftables.conf"
    echo "  Do this only if you can reach the machine physically or via console."
  else
    echo "  No firewall tool found. Install ufw (Debian/Ubuntu) or firewalld (Fedora)."
  fi
else
  run /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on
  run /usr/libexec/ApplicationFirewall/socketfilterfw --setstealthmode on
fi

# ------------------------------------------------------------ local-only binds
say "Bind services to localhost instead of the whole network"
echo "  A service on 0.0.0.0 is reachable by every device on your network."
echo "  Common fixes (run only for services you actually use):"
echo "    Docker:  publish as 127.0.0.1:PORT:PORT instead of PORT:PORT"
echo "    Dev servers: --host 127.0.0.1"
echo "    SSH:     ListenAddress 127.0.0.1 in /etc/ssh/sshd_config (local tunnels only)"

# ------------------------------------------------------------ remote access
say "Remote-access software"
found=0
for t in teamviewer anydesk rustdesk vncserver x11vnc; do
  if have "$t"; then
    found=1
    echo "  $t is installed. If you do not use it, remove it:"
    echo "    sudo systemctl disable --now $t 2>/dev/null; sudo apt remove $t"
  fi
done
[ "$found" -eq 0 ] && echo "  None of the common remote-access tools found."

say "Next"
if [ "$APPLY" -eq 0 ]; then
  echo "  Review the plan above, then re-run: sh lockdown.sh --apply"
else
  echo "  Applied. Verify with: sh local-scan.sh"
fi
echo "  Accounts are separate: see account-lockdown.md"
