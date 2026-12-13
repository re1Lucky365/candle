# Open-Source Security Tools

Free, open-source tools for defending your own systems. Every entry links to the
project's own repository or site. **Verify before you run:** check the project's
stars, last commit, release signatures and issue tracker. A security tool is a
privileged program — installing one from an unvetted fork is how people get
compromised while trying to get safer.

## Code and dependency scanning

| Tool | What it does |
|---|---|
| [Semgrep](https://github.com/semgrep/semgrep) | Static analysis for many languages; fast custom rules |
| [Trivy](https://github.com/aquasecurity/trivy) | Vulnerabilities in containers, filesystems, IaC and dependencies |
| [Syft](https://github.com/anchore/syft) + [Grype](https://github.com/anchore/grype) | Build a software bill of materials, then scan it |
| [Bandit](https://github.com/PyCQA/bandit) | Python-specific security linting |
| [Gitleaks](https://github.com/gitleaks/gitleaks) | Finds secrets committed to git history |
| [TruffleHog](https://github.com/trufflesecurity/trufflehog) | Secret scanning across repos and CI |

## Host and endpoint

| Tool | What it does |
|---|---|
| [Lynis](https://github.com/CISOfy/lynis) | Linux/macOS system hardening audit |
| [OpenSCAP](https://www.open-scap.org/) | Compliance and configuration scanning against baselines |
| [osquery](https://osquery.io/) | SQL queries over OS state — processes, users, sockets |
| [Wazuh](https://wazuh.com/) | Host intrusion detection, log analysis, file integrity monitoring |
| [Velociraptor](https://docs.velociraptor.app/) | Endpoint visibility and incident response collection |
| [ClamAV](https://www.clamav.net/) | Antivirus engine, mainly for mail and file scanning |

## Network

| Tool | What it does |
|---|---|
| [Wireshark](https://www.wireshark.org/) | Packet capture and protocol analysis |
| [Zeek](https://zeek.org/) | Network security monitor producing structured logs |
| [Suricata](https://suricata.io/) | IDS/IPS with rule-based detection |
| [Nmap](https://nmap.org/) | Port and service discovery on networks you own |
| [Pi-hole](https://pi-hole.net/) / [AdGuard Home](https://adguard.com/adguard-home/overview.html) | DNS-level ad and tracker blocking for your whole home network |
| [OpenSnitch](https://github.com/evilsocket/opensnitch) | Per-application outbound firewall for Linux |

## Malware and forensic analysis

| Tool | What it does |
|---|---|
| [YARA](https://github.com/VirusTotal/yara) | Pattern matching for malware families |
| [Volatility 3](https://github.com/volatilityfoundation/volatility3) | Memory forensics |
| [Autopsy](https://www.autopsy.com/) | Disk image forensics |
| [MISP](https://www.misp-project.org/) | Threat intelligence sharing platform |
| [TheHive](https://thehive-project.org/) | Case management for incidents |
| [Sigma](https://github.com/SigmaHQ/sigma) | Vendor-neutral detection rules, portable to most SIEMs |

## Mobile

| Tool | What it does |
|---|---|
| [MobSF](https://github.com/MobSF/Mobile-Security-Framework-MobSF) | Static and dynamic analysis of APK/IPA files |
| [Exodus Privacy](https://exodus-privacy.eu.org/) | Shows which trackers an Android app embeds, before you install |
| [MVT](https://github.com/mvt-project/mvt) | Checks iOS/Android backups for known spyware indicators |
| [jadx](https://github.com/skylot/jadx) / [apktool](https://apktool.org/) | Decompile and inspect an APK you already have |
| [Frida](https://frida.re/) | Dynamic instrumentation for your own test devices |

## Passwords, encryption, privacy

| Tool | What it does |
|---|---|
| [Bitwarden](https://bitwarden.com/) / [KeePassXC](https://keepassxc.org) | Password managers (KeePassXC is fully offline) |
| [VeraCrypt](https://www.veracrypt.fr/) | Full-disk and container encryption |
| [Cryptomator](https://cryptomator.org/) | Client-side encryption for cloud storage |
| [uBlock Origin](https://ublockorigin.com/) | Blocks ads and trackers in the browser |
| [Tor Browser](https://www.torproject.org/) | Anonymising browser |

## Threat intelligence feeds

- [MITRE ATT&CK](https://attack.mitre.org/) — adversary techniques, the shared vocabulary for reporting
- [CVE / NVD](https://nvd.nist.gov/) — published vulnerabilities
- [CISA KEV](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) — vulnerabilities known to be exploited in the wild
- [Have I Been Pwned](https://haveibeenpwned.com/) — breach exposure for your email

## On "global monitoring"

There is no product that sees all global network activity. Real visibility comes
from overlapping feeds: threat intelligence (above), your own DNS and network
logs, endpoint telemetry, and provider notices. Anything marketed as complete
global surveillance of individuals is either a scam or a crime — and building it
against people who have not consented is unlawful regardless of intent.
