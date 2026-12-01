# Stealth AdBlock (Anti-Detect)

Systemless root hosts-adblocker for **KernelSU Next** and **Magisk**. Blocks ad/tracker domains system-wide (apps + browsers) with no VPN, no proxy app and no local ports, and keeps connectivity-check / SDK handshake domains unblocked so apps are less likely to complain.

## What it does
- Builds a hosts list daily (GitHub Actions) from StevenBlack, OISD and Yoyo, minus an anti-detect whitelist (exact + subdomain match).
- Mounts it systemlessly at `/system/etc/hosts`.
- Rebuilds the live hosts file on every boot, applying **your** whitelist and custom blocks.
- Flushes the resolver cache after boot.

## Your own whitelist / blocklist (no reflashing)
Edit these on the device, then reboot:
- `/data/adb/stealth_adblock/whitelist.txt` — domains never blocked (use this when an app shows "ad blocker detected", won't load, or shows "no internet").
- `/data/adb/stealth_adblock/custom_block.txt` — extra domains to block.

## Honest limitations (hosts blocking cannot fix these)
1. **Websites with bait/DOM detection** (e.g. "Please disable adblock" walls): hosts can't hide page elements or inject scripts. Use **Firefox + uBlock Origin** with the *Adblock Warning Removal List* / *AdGuard Anti-Adblock* lists, or Brave. This module + uBlock together is the strongest combo.
2. **Server-side ads (YouTube, many video apps):** ads come from the same domains as the content, so they can't be blocked by domain. Use a patched/alternative client instead.
3. **Apps with hardcoded IPs or their own DNS-over-HTTPS** bypass hosts entirely (so they aren't blocked, but also can't detect anything).
4. **Mount / root detection:** apps that look for root or the hosts overlay are a separate problem. Use KernelSU Next's susfs hiding or a hide module and configure it for the apps in question.
5. Blocked domains are refused instantly (`0.0.0.0`). An app that actively probes an ad domain can notice that. If one app misbehaves, add that app's ad-SDK domain to `whitelist.txt`.
