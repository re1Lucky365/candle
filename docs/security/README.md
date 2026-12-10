# Personal Security Toolkit

Practical material for protecting your own devices, accounts and data — and for
documenting what happened if someone has been using your identity.

![license: MIT OR Apache-2.0](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-blue)
![checks: read-only](https://img.shields.io/badge/checks-read--only-brightgreen)
![deps: Dependabot](https://img.shields.io/badge/deps-dependabot-informational)
![secrets: TruffleHog](https://img.shields.io/badge/secrets-trufflehog-informational)

| Document | Use it when |
|---|---|
| [account-hardening.md](account-hardening.md) | Locking down email, social, bank and work logins |
| [device-audit.md](device-audit.md) | Checking a phone or computer for spyware or unwanted access |
| [open-source-tools.md](open-source-tools.md) | Choosing free, open-source tools to scan, monitor or investigate |
| [evidence-log.md](evidence-log.md) | Recording incidents so a report to an agency or platform holds up |
| [threat-detect.sh](threat-detect.sh) | **Start here** — one run, every check, scored HIGH/MED (`sh threat-detect.sh`) |
| [local-scan.sh](local-scan.sh) | A read-only self-check of a machine you own (`sh local-scan.sh`) |
| [lockdown.sh](lockdown.sh) | Closing inbound network access (`sh lockdown.sh`, then `--apply`) |
| [account-lockdown.md](account-lockdown.md) | Revoking sessions, tokens and connected apps on your accounts |
| [access-control-policy.md](access-control-policy.md) | Who may hold a key or badge, what authorises them, and what they may do |
| [key-hierarchy.md](key-hierarchy.md) | Which key unlocks what, where it lives, rotation and compromise steps |

## Ground rules

- **Your own systems only.** Everything here assumes you own the device, the
  account or the network, or have written permission to test it. Scanning or
  accessing systems you do not own is a crime in most jurisdictions, regardless
  of intent.
- **Nothing here is a substitute for a professional.** If you suspect an active
  intrusion, identity theft involving money, or a safety risk, contact a lawyer,
  your bank, and local police.
- **Order of operations when an account is compromised:** secure the recovery
  email first, then the account, then everything connected to it. Changing a
  password on an account whose recovery email is still controlled by someone
  else accomplishes nothing.
