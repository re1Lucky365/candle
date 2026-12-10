# Key Hierarchy

Which key opens what, where each one lives, and what to do when one leaks.
Companion to `access-control-policy.md`.

## The hierarchy

```
Master password  (memory only, never written)
│
├── Password-manager vault
│   ├── Account passwords            → logins
│   ├── TOTP seeds                   → second factor
│   ├── API tokens / PATs            → code, CI, automation
│   └── Recovery codes               → 2FA bypass, one-time
│
├── Recovery key  (offline, sealed)  → vault recovery if master is lost
│
└── Device encryption key            → disk (FileVault / LUKS / BitLocker)
    └── Protected by the OS login password, which the master unlocks
```

**The rule that makes the hierarchy work:** a parent key must never be stored
where a child key is stored. If your recovery key sits in the vault it recovers,
losing the vault loses both. If your disk key is written in a note on that disk,
the encryption protects nothing.

## What each key is for

| Key | Unlocks | Stored | Never |
|---|---|---|---|
| Master password | The vault, and therefore everything below | Your memory | Written, photographed, reused anywhere |
| Recovery key | The vault, when the master is forgotten | Paper, sealed, offline; location recorded without the value | Emailed, in notes, in a photo, in the vault itself |
| Account passwords | One account each | Vault | Reused across sites |
| TOTP seeds | Second factor | Vault (or a separate authenticator) | Screenshotted with the code visible |
| PATs / API tokens | One system, one scope | Vault or secret manager | In a repo, in shell history, in a chat |
| Device encryption key | One disk | Held by the OS | Written down next to the device |

## Recovery keys: the specific failure to avoid

A recovery key shown once on a screen is at its most exposed moment. The safe
sequence is:

1. Copy it **by hand** onto paper, or into the vault on a device you trust.
2. Confirm the copy is correct by reading it back.
3. Delete any screenshot, `.txt` file, or clipboard history containing it.
4. Store the paper offline — not in the same bag as the device it recovers.

If it was ever screenshotted, pasted into a chat, or saved as a text file, treat
it as public and regenerate it. A key that has been seen by a camera, a cloud
photo backup, or a messaging server is no longer a secret.

## Rotation schedule

| Key | Rotate |
|---|---|
| Master password | Every 12 months, and immediately on any suspicion |
| Recovery key | After any exposure, and after any use |
| Account passwords | On breach notice, on departure of anyone who knew them, annually otherwise |
| PATs / API tokens | Every 90 days; revoke unused immediately |
| Device encryption key | On device transfer, sale, or repair by a third party |
| Shared secrets | The moment a person with access leaves |

## Compromise runbook

Work top-down. Rotating a child before the parent is pointless — an attacker
holding the master simply reads the new child.

1. **Assume everything below the exposed key is compromised.** Write down which
   keys that is, before changing anything.
2. **Revoke sessions and tokens first.** Live sessions and PATs survive a password
   change; they are the fastest path back in.
3. **Rotate from a clean device.** Never type a new master into the machine you
   suspect — it captures the replacement as you type it.
4. **Rotate children** — account passwords, TOTP seeds, API tokens.
5. **Regenerate recovery codes** and the recovery key; destroy the old copies.
6. **Verify** by signing in from a second device and confirming the old credential
   fails.
7. **Record** the date, what leaked, what was rotated, and reference numbers in
   `evidence-log.md`.
8. **Watch** the access logs for two weeks for attempts with the old credential —
   a hit proves the leak is being used and tells you by whom, if the source logs
   an IP.

## Where this fits

- Policy and roles: `access-control-policy.md`
- Account-side revocation steps: `account-lockdown.md`
- Evidence and reporting: `evidence-log.md`
- Automated check for keys committed to a repo: `threat-detect.sh`
