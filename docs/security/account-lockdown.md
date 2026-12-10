# Shut Off Access to Your Accounts

Access does not only come from a password. Every session, connected app, token
and old device is a way in. Work in this order — recovery channel first, because
resetting anything else is pointless while someone else controls your recovery.

## 0. Before you start

- Do this from a device you believe is clean (see `device-audit.md`).
- Have your password manager and authenticator app ready.
- Expect to be signed out everywhere. Save any recovery codes before you begin.

## 1. Email — the master key

**Google:** myaccount.google.com/security
- *Your devices* → sign out every device you don't recognise.
- *Recent security activity* → review; if there are logins you didn't make, change
  the password **after** checking recovery options.
- *Third-party apps with account access* → remove everything you don't actively use.
- *App passwords* → delete all. Each one bypasses 2FA entirely.
- *Recovery email / phone* → must be yours. If not, this is the first fix.
- Gmail → Settings → *Forwarding and POP/IMAP* → delete unknown forwarding addresses.
- Gmail → Settings → *Filters* → delete rules you didn't create (a hidden forward
  rule is the classic takeover trick).

**Microsoft:** account.microsoft.com/security
- *Sign-in activity* → sign out everywhere.
- *Security info* → remove old emails/phones.
- *App passwords* → revoke all.

**Apple:** appleid.apple.com
- *Devices* → remove every device you don't own.
- *Sign-In & Security* → revoke app-specific passwords.

## 2. GitHub — where your code and keys live

github.com/settings
- *Sessions* → sign out of all other sessions.
- *Applications → Authorized OAuth Apps* → revoke anything unfamiliar. An OAuth
  app with `repo` scope can read and write every repository you can.
- *Applications → Installed GitHub Apps* → uninstall unused.
- *Developer settings → Personal access tokens* → revoke all; if you need one,
  create a fine-grained token with an expiry.
- *SSH and GPG keys* → delete keys you don't recognise. An unknown SSH key is
  persistent access that survives a password change.
- *Security → Deploy keys* on each repo → remove unknown keys.
- *Security log* → check for pushes, key additions and app installs you didn't do.

## 3. Social and messaging

- **Meta (Facebook/Instagram):** Settings → *Password and security* → *Where
  you're logged in* → log out all; *Apps and websites* → remove all unknown;
  *Login alerts* on.
- **TikTok / X / LinkedIn:** same three screens — active sessions, connected
  apps, login alerts.
- **Messaging:** check *linked devices* (WhatsApp, Signal, Telegram) and remove
  any device you don't hold.

## 4. Banking and money

- Call the fraud line, don't just use the app. Ask them to revoke all digital
  access, re-enable alerts, and note the call reference.
- Remove stored payees you didn't add.
- Freeze credit at all three bureaus if anything was opened in your name.

## 5. Passwords and 2FA, after revocation

- Change the password on every account that shared the compromised one — from the
  clean device, into the password manager.
- Prefer passkeys; otherwise an authenticator app, never SMS.
- Regenerate backup codes and store them offline.

## 6. Phone number

- Carrier fraud department: ask for a **port-out PIN** and an account passcode,
  in writing.
- If codes are going somewhere you don't control, the carrier is the call to
  make — not the platform.

## 7. Prove it is closed

- Re-check each *active sessions* screen the next day; something that reappears
  means the password or recovery channel is still compromised.
- Run `local-scan.sh` on your computer and re-run `device-audit.md` on your phone.
- Log every step with its date and reference number in `evidence-log.md`.
