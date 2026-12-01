# Stealth AdBlock (Anti-Detect)

Systemless root hosts-adblocker for **KernelSU Next** and **Magisk**. Blocks ad/tracker domains system-wide (apps + browsers) with no VPN, no proxy app and no local ports, and keeps connectivity-check / SDK handshake domains unblocked so apps are less likely to complain.

## What it does
- Builds a hosts list daily (GitHub Actions) from StevenBlack, OISD (small) and Yoyo, minus an anti-detect whitelist (exact + subdomain match). The build fails instead of publishing if the sources return too little data.
- Mounts it systemlessly at `/system/etc/hosts`.
- Rebuilds the live hosts file on every boot and whenever you save in the WebUI, applying **your** whitelist and custom blocks.

## WebUI (edit whitelist / blocklist without reflashing)
- **KernelSU / KernelSU Next:** Manager → Modules → *Stealth AdBlock* → open the WebUI.
- **Magisk:** Magisk has no WebUI of its own. Use an app that implements the KernelSU WebUI API (for example KsuWebUI or MMRL), or edit the files below by hand.

In the WebUI you can add/remove domains in the **Whitelist** and the **Custom blocklist**, search them, check whether a domain is blocked right now, and press **Save & apply**. Whitelisting a domain also whitelists its subdomains, and the whitelist wins over the blocklist.

Manual alternative (then reboot, or run `sh /data/adb/modules/stealth_adblock_ksu/stealthctl.sh apply` as root):
- `/data/adb/stealth_adblock/whitelist.txt`: domains never blocked. Use it when an app shows "ad blocker detected", won't load, or shows "no internet".
- `/data/adb/stealth_adblock/custom_block.txt`: extra domains to block.

## Honest limitations (hosts blocking cannot fix these)
1. **Websites with bait/DOM detection** ("Please disable adblock" walls): hosts can't hide page elements or inject scripts. Use **Firefox + uBlock Origin** with the *Adblock Warning Removal List* / *AdGuard Anti-Adblock* lists, or Brave. This module + uBlock together is the strongest combo.
2. **Server-side ads (YouTube, many video apps):** ads come from the same domains as the content, so they can't be blocked by domain. Use a patched/alternative client.
3. **Apps with hardcoded IPs or their own DNS-over-HTTPS** bypass hosts entirely.
4. **Mount / root detection** is a separate problem. Use KernelSU Next's susfs hiding or a hide module for the apps in question.
5. Blocked domains are refused instantly (`0.0.0.0`). An app that actively probes an ad domain can notice that. If one app misbehaves, add that app's ad-SDK domain to the whitelist.
6. Bigger lists mean slower DNS lookups on Android (the system re-reads the hosts file). That is why OISD **small** is used. Switch to `big.oisd.nl` in `scripts/build_hosts.py` only if you accept that.
