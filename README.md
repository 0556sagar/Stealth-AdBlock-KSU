# Stealth AdBlock (Anti-Detect)

Systemless Root AdBlocker for **KernelSU Next** and **Magisk** designed to block ads and trackers across apps and browsers **without triggering Anti-Adblock detection**.

## How Anti-Adblock Bypass Works
1. **Smart SDK & Connectivity Whitelisting:** Keeps captive portal checks (`connectivitycheck.gstatic.com`), IMA SDK handshakes, and core app telemetry intact so apps do not flag "AdBlocker Detected" or "No Internet".
2. **Instant `0.0.0.0` Sinkhole + DNS Flush:** Immediately drops ad requests cleanly without hanging sockets or exposing local proxy ports (`127.0.0.1` loopback connections are often scanned by anti-adblock scripts).
3. **Systemless Mount (`susfs` / KSU Next friendly):** Uses standard `/system/etc/hosts` overlay without VPN interfaces or suspicious background proxy apps.

## Automated Workflow
- GitHub Actions runs daily at `00:00 UTC` (and on every push) via `.github/workflows/auto-update-release.yml`.
- Fetches fresh blocklists, applies the anti-detect whitelist, builds a flashable `.zip` module, and publishes it to **Releases (`latest`)**.
