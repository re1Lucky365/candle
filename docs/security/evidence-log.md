# Evidence Log

Use this to record incidents as they happen. Agencies, platforms and courts act
on dated, specific, verifiable records — not on recollection. Fill a row the day
something occurs, while the details are exact.

## What each entry needs

1. **When** — date and local time, with timezone.
2. **Where** — platform, URL or handle, and the account name shown.
3. **What** — one factual sentence. No adjectives, no conclusions.
4. **Evidence** — screenshot filename and, where possible, the URL it was taken
   from. Screenshot the **URL bar and the timestamp** in the same frame.
5. **Action taken** — report filed, reference number issued, response received.

## Log

| # | Date / time | Platform / source | Account or URL | What happened (factual) | Evidence file | Action / reference # |
|---|---|---|---|---|---|---|
| 1 | | | | | | |
| 2 | | | | | | |
| 3 | | | | | | |

## Preserving evidence

- Save screenshots as `YYYY-MM-DD_platform_short-description.png` so they sort
  chronologically.
- Keep the **original** files; never crop or annotate the only copy.
- For each file, record a checksum so you can show it has not been altered:

  ```sh
  sha256sum evidence/2026-12-10_facebook_page.png
  ```

  Put the output in a text file next to the images, or in this document.
- Export platform data rather than only screenshotting it: Google Takeout, Meta
  "Download your information", GitHub account export. Exports carry metadata
  that screenshots lose.
- Keep a second copy somewhere the incident cannot reach — a USB drive or a
  trusted person's device. If an account is compromised, so is anything stored
  in it.

## Where to report

| Situation | Where | Notes |
|---|---|---|
| Identity theft, accounts opened in your name | https://identitytheft.gov | Produces an FTC Identity Theft Report |
| Fraud, scams, deceptive business practice | https://reportfraud.ftc.gov | Feeds the Consumer Sentinel database |
| Cyber intrusion, malware, account takeover | https://www.ic3.gov | FBI; include dates, IPs if known, and losses |
| Consumer protection, state law violations | Your state Attorney General's consumer division | Attach the summary and this log as exhibits |
| Stalkerware / device surveillance | Local police + https://stopstalkerware.org | Preserve the device before wiping |
| Platform content or impersonation | The platform's own report flow | Record every reference number |
| Phone number misuse, SIM swap | Your carrier's fraud department | Ask for a port-out lock in writing |

## Writing the narrative

When you summarise the log for an agency, keep it to: who you are, what was
taken or misused, when you noticed, what you did, what it cost you, and what you
want done. Attach the log and evidence as numbered exhibits. Avoid speculation
about who is responsible unless you can support it — an unsupported accusation
weakens an otherwise strong report.
