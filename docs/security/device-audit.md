# Device Audit: Phones and Computers

Use this when a device behaves oddly, when an account was accessed from a device
you do not recognise, or when you suspect stalkerware.

## Android

1. **Accessibility services** — Settings → Accessibility → Downloaded/Installed
   services. Stalkerware almost always needs Accessibility to read screens and
   messages. Disable anything you did not turn on yourself.
2. **Device admin apps** — Settings → Security → Device admin apps. An app with
   device-admin rights can wipe or lock the phone and resist uninstall.
3. **Notification access** — Settings → Notifications → Device & app
   notifications. Anything here can read every notification, including 2FA codes.
4. **Install unknown apps / sideloading** — Settings → Apps → Special access.
   Turn off for every app that does not genuinely need it.
5. **Play Protect scan** — Play Store → profile → Play Protect → Scan. It is not
   exhaustive, but it catches known families.
6. **Battery and data outliers** — Settings → Battery / Network → per-app usage.
   Persistent background location + data use from an app you don't recognise is
   a signal.
7. **Google account devices** — myaccount.google.com → Security → Your devices.
   Sign out anything unfamiliar; check recent security activity.

For a deeper look at known commercial spyware indicators, use **MVT**
(https://github.com/mvt-project/mvt) from a computer, following its instructions
for Android and iOS backups.

## iPhone

1. **Profiles & device management** — Settings → General → VPN & Device
   Management. Remove any configuration profile or MDM enrolment you did not
   install. This is the single most common iOS spyware vector.
2. **VPN** — if a VPN is configured that you did not set up, it can route all
   traffic through someone else's server. Remove it.
3. **App passwords / trusted devices** — Apple ID → Sign-In & Security. Review
   trusted devices and remove old ones.
4. **Screen Time** — Settings → Screen Time. A Screen Time passcode set by
   someone else can restrict your ability to remove things.
5. **Jailbreak signs** — unfamiliar apps such as Cydia/Sileo, or apps that will
   not uninstall.

## Computers

- **macOS:** check Login Items, LaunchAgents/LaunchDaemons
  (`~/Library/LaunchAgents`, `/Library/LaunchDaemons`), configuration profiles,
  and remote-management tools you did not install.
- **Windows:** check Task Manager → Startup, Scheduled Tasks, installed
  programs, and remote-access tools (AnyDesk, TeamViewer, Quick Assist). An
  unexpected remote-access tool is a live intrusion, not spyware.
- **Both:** review browser extensions; an extension can read every page and
  every cookie you have.

## If you find something

1. Do **not** wipe immediately if you intend to report it — a wipe destroys the
   evidence. Photograph the settings screens first.
2. Change passwords **from a different, clean device**. A compromised device can
   capture new passwords as you type them.
3. Remove the app or profile, then change passwords again.
4. Factory reset is the reliable fix when you cannot identify the cause. Back up
   only documents and photos, never a full app backup, which can restore the
   malware.
5. Report stalkerware to the platform's abuse channel and to police if someone
   in your life is a suspect. In the US, the Coalition Against Stalkerware
   (https://stopstalkerware.org) has a removal guide and victim resources.

## What "detection" realistically means

No app can tell you with certainty that a phone is clean. A phone that has been
compromised by a determined attacker with a zero-day may show nothing at all.
The practical test is: were there unauthorised actions (logins, messages, money
moves) from this device or account? That evidence, not a scan result, is what
agencies and platforms act on.
