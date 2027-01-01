# Stealth AdBlock

Systemless hosts-based ad/tracker blocker for **KernelSU Next** and **Magisk**. It does not create a VPN, local proxy, or app-facing blocking service. The normal Android hosts resolver is used, so there is no VPN notification or in-app overlay from this module.

## Install

1. Download the ZIP from [GitHub Releases](https://github.com/0556sagar/Stealth-AdBlock-KSU/releases/latest).
2. Install in KernelSU Next or Magisk and reboot.
3. Open the module WebUI (KernelSU Next) to manage the whitelist and custom blocklist.
4. Confirm the WebUI reports **Active**. **Mount inactive** means the live `/system/etc/hosts` does not match the module payload.

## Blocking algorithm

1. GitHub Actions fetches multiple independent public ad/tracker sources.
2. Each source is parsed and validated independently. Invalid hostnames, comments, malformed rules, and unsafe entries are discarded.
3. The build requires at least two healthy sources and at least 50,000 unique valid domains. A failed or truncated update never replaces the previous generated hosts file.
4. Only OS connectivity-check domains are exempt by default. Ad SDK, ad-serving, and measurement domains are not blanket-whitelisted.
5. At boot and when the WebUI applies changes, the module merges the generated list with the user's custom blocks, removes whitelist matches (including subdomains), deduplicates entries, validates the final count, and writes the payload only after the temporary file is complete.
6. The WebUI reports the live blocked count and whether the active systemless hosts file matches the module payload; it does not infer protection merely from the module being enabled.

## User lists

- `/data/adb/stealth_adblock/whitelist.txt`: one domain per line. A listed domain and its subdomains are exempt.
- `/data/adb/stealth_adblock/custom_block.txt`: one additional domain per line.
- Root-shell status: `sh /data/adb/modules/stealth_adblock_ksu/stealthctl.sh status`.
- Check a domain: `sh /data/adb/modules/stealth_adblock_ksu/stealthctl.sh check example.com`.

The whitelist takes precedence over the custom blocklist and generated sources. Use it only for domains whose blocking breaks a required app function.

## What apps can observe

This module exposes no VPN interface, local proxy, notification, or app overlay. However, a network-aware app may infer that a request is blocked when an ad endpoint fails. This is a consequence of DNS/hosts filtering, not a visible "adblock enabled" flag. The module does not spoof app integrity, hide root, patch apps, or defeat anti-cheat/anti-tamper checks.

## Limitations and safety

- Hosts filtering works only when an app uses Android's normal hostname resolution and respects the system hosts file. Apps with their own DNS-over-HTTPS, hard-coded IPs, or custom network stacks can bypass it.
- Ads served from the same host as app content cannot reliably be separated by a hosts file. YouTube and similar services are examples.
- Hosts filtering cannot remove page elements or defeat JavaScript/DOM anti-adblock checks. Browser cosmetic filtering requires a browser content blocker.
- A whitelist entry intentionally allows that domain and all subdomains.
- Another root module that replaces or mounts `/system/etc/hosts` may override this module. Use only one hosts-provider module.
- Removing an ad SDK domain may break consent prompts, app features, or telemetry. Review app behavior and add a narrow whitelist entry if a required feature stops working.
- A successful ZIP build verifies scripts and packaging, not real-world blocking on every device/app/network. Device-side testing is required.

## Build and test

`python3 -m unittest discover -s scripts -p 'test_*.py'` runs parser/validation tests. The release workflow then downloads live sources, validates the combined list, packages the module, and publishes the ZIP to the public `latest` release.
