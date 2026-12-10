# Access-Control Policy

Who may hold a key, wear a badge, or run a command — and what authorises them to.
Written for a single owner with a small circle of trusted people; scale the roles
as the circle grows.

## 1. Scope

This policy covers every way into your systems:

- **Keys** — master password, recovery keys, device encryption keys, API tokens.
- **Badges** — physical access cards, fobs, and the digital equivalent (a token
  that authenticates you to a building, a door, or a console).
- **Permissions** — what each account, token or badge is allowed to do.
- **License** — the authority under which access is granted at all.

## 2. Authority: the license to access

No one gets access without one of these, in writing:

| Basis | Applies to | Evidence to keep |
|---|---|---|
| Ownership | Your own devices, accounts, keys | Receipt, account record |
| Written authorisation | A family member's device, an employer's system | Signed scope letter naming the system and dates |
| Legal process | A system you are compelled to preserve | Court order, subpoena, preservation letter |
| Contract | A client or employer system | Engagement letter, SOW, or AUP acknowledgement |

If none applies, the answer is no. "I thought it was mine" and "they gave me the
password" are not authority. Scanning, logging into, or recovering data from a
system without a basis above is unlawful in most jurisdictions regardless of
intent — this is the boundary that keeps a defensive toolkit defensive.

**License of this toolkit itself:** the scripts and documents in `docs/security/`
are part of this repository and are distributed under the repository's own terms
— MIT OR Apache-2.0 (see `LICENSE-MIT` and `LICENSE-APACHE`). They come with no
warranty and no support obligation.

## 3. Roles

| Role | Holds | May |
|---|---|---|
| **Owner** | Master key, recovery key, all badges | Everything, including granting and revoking access |
| **Administrator** | Scoped admin credential, one badge | Manage users and settings in the systems delegated to them; may not hold the master key |
| **Operator** | Scoped credential | Perform the delegated task only — deploy, back up, run a scan |
| **Auditor** | Read-only credential | Read logs, run `threat-detect.sh`, review access; may not change anything |
| **Guest** | Time-boxed badge or guest credential | Access one named resource for a named period |

One person may hold more than one role. One role is never shared between people
— shared credentials destroy accountability, which is the entire point of a log.

## 4. Credential classes

| Class | Example | Lifetime | Storage |
|---|---|---|---|
| Master key | Password-manager master password | Until rotation or suspicion | Memory only; never written, never typed into an untrusted device |
| Recovery key | Printed recovery code, sealed envelope | Until used or exposed | Offline, physically secured, single copy location noted |
| Badge | Building card, hardware security key | Employment or membership period | On the person; loss reported same day |
| Scoped credential | GitHub PAT, API key, deploy key | 90 days maximum | Secret manager or password manager; never in a repo |
| Session | Browser or SSH session | Hours | Revocable; reviewed at each access review |

Rules that apply to every class:

1. **Least privilege** — the smallest scope that does the job. Read-only unless
   writing is the job.
2. **Single purpose** — one token per system and per task, so revocation is surgical.
3. **Expiry by default** — anything without an expiry date is a permanent backdoor.
4. **No plaintext** — not in notes, chat, screenshots, ticket comments, or a file
   called `recovery_key.txt`. A screenshot of a key is a copy of the key.
5. **No sharing** — no credential is ever passed between two people.

## 5. Permission matrix

| Capability | Owner | Admin | Operator | Auditor | Guest |
|---|---|---|---|---|---|
| Hold master / recovery key | yes | no | no | no | no |
| Grant or revoke access | yes | delegated systems | no | no | no |
| Rotate credentials | yes | own scope | no | no | no |
| Run threat detection | yes | yes | yes | yes | no |
| Change firewall / close ports | yes | yes | no | no | no |
| Read logs and evidence | yes | yes | own task | yes | no |
| Delete data or evidence | yes | no | no | no | no |
| Access outside named scope | yes | no | no | no | no |

## 6. Badges (physical access)

- A badge identifies a person. It is never lent, propped open for, or left on a
  desk. Tailgating defeats every electronic control behind the door.
- **Lost or stolen:** report immediately, revoke the credential the same day,
  reissue only after the old one is confirmed dead in the access log.
- **Departure:** collect the badge before the last day, not after.
- **Log:** the door system's log is the evidence. Keep it; it is what proves who
  was where when a dispute or incident arises.

## 7. Revocation

Revoke immediately, before investigating:

- Credential exposure of any kind (screenshot, email, chat, lost device).
- Departure of a person with any access.
- Suspicious activity in a session or access log.
- A device that held keys is lost, sold, or repaired by someone else.

Revocation order: **sessions → tokens → passwords → keys → badges.** Revoking a
password while a live session or token survives accomplishes nothing.

Verify revocation actually took effect — sign in from a second device and confirm
the old credential fails. Log the date, what was revoked, and the reference
number in `evidence-log.md`.

## 8. Review

| Cadence | What |
|---|---|
| Quarterly | Full access review: every role, token, badge, and active session |
| On any incident | Full review, not just the affected system |
| On any departure | That person's access, everywhere, same day |
| Annually | Re-read this policy; confirm it still matches how you actually work |

## 9. Break-glass

One sealed, offline emergency credential exists for the case where the master key
is unavailable and recovery is otherwise impossible. It is stored physically,
its location is recorded without the value, and **every use is logged and
triggers a rotation of everything it could reach.**

## 10. Enforcement

A policy nobody checks is decoration. The checks are: the quarterly review, the
revocation log, and `threat-detect.sh` reporting a HIGH when an unexpected
listener, root account, or key appears. If a control is not worth checking, delete
it from this document rather than pretending it exists.
