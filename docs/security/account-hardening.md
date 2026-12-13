# Account Hardening

Work top to bottom. Each step assumes the ones above it are done.

## 1. Secure the recovery channel first

Every account you will harden sends password resets to one email address and one
phone number. If those are not yours, nothing else matters.

- Sign in to your email provider and check **recovery email and recovery phone**.
  Remove anything you do not recognise.
- Check **forwarding rules and filters** — a common takeover trick is a hidden
  rule that forwards your mail to someone else. Delete unfamiliar rules.
- Check **connected apps / OAuth grants** (Google: Security → Third-party apps;
  Microsoft: App passwords & consent). Revoke anything you do not use.
- Check **active sessions** and sign out everywhere. Do this again after
  changing the password.

## 2. Replace passwords with passkeys where offered

Passkeys (FIDO2) are phishing-resistant: there is no code to type and no
password to steal. Google, Microsoft, Apple, GitHub and most banks now support
them. Where passkeys are not offered, use an authenticator app rather than SMS —
SMS is defeatable by SIM swap.

- Password manager: Bitwarden (https://bitwarden.com) or KeePassXC
  (https://keepassxc.org). One unique password per site, generated.
- Never reuse the password on your email account anywhere else.
- Store the 2FA **recovery codes** offline (printed or in the password manager),
  not in your email.

## 3. Close the ways back in

| Vector | What to check |
|---|---|
| Old devices | Sign out of every device you no longer use; remove them from the account |
| App passwords | Google/Microsoft "app passwords" bypass 2FA — revoke all you do not need |
| Delegated access | Gmail delegation, Meta "linked accounts", shared family accounts |
| Third-party logins | "Sign in with Google/Facebook" apps holding access to other services |
| Backup codes | Regenerate after any suspected compromise |

## 4. Carrier (protects your phone number)

- Set a **port-out PIN / account passcode** with your carrier, in writing.
- Ask the carrier to require in-store ID for any SIM change.
- If your number is being used to receive codes for accounts you don't control,
  the carrier's fraud department is the correct first call, not the platform.

## 5. Reduce what is public

- Search your own name and email; request removal from people-search sites.
- Turn off public visibility of phone number, email and address on social
  profiles, and check what a logged-out browser can see.
- Review geotagged photos: EXIF data and location tags reveal home and work.

## 6. Credit and identity (US)

- Freeze your credit with Equifax, Experian and TransUnion — free, and
  reversible. A freeze blocks new accounts in your name.
- Pull your free reports at https://www.annualcreditreport.com.
- File an identity theft report at https://identitytheft.gov if anything was
  opened in your name; it produces an FTC Identity Theft Report you can attach to
  police and creditor disputes.

## 7. Ongoing

- Turn on login alerts for email, banking and social accounts.
- Check https://haveibeenpwned.com quarterly for new breaches.
- Re-run steps 1 and 3 after any breach notice.
