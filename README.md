# Stealth AdBlock

Systemless hosts-based ad/tracker blocker for **KernelSU Next** and **Magisk**. No VPN, local proxy, notification, or in-app overlay is created.

## Install

1. Download the ZIP from [GitHub Releases](https://github.com/0556sagar/Stealth-AdBlock-KSU/releases/latest).
2. Install/update in KernelSU Next or Magisk and reboot.
3. Manage whitelist/custom domains in the KernelSU WebUI.
4. Confirm WebUI reports **Active**; **Mount inactive** means the live hosts file does not match the module payload.

## Large blocklist

The automated builder combines:
- [1Hosts Xtra](https://github.com/badmojr/1Hosts) — aggressive, large ad/tracker/privacy list.
- [StevenBlack hosts](https://github.com/StevenBlack/hosts).
- [OISD small](https://oisd.nl/).
- [PGL Yoyo ad servers](https://pgl.yoyo.org/adservers/).

The build validates domains, deduplicates across sources, exempts only a small set of Android connectivity-check hosts, and requires at least **1,000,000 unique domains** from at least two healthy sources. If sources fail, are truncated, or the combined count falls below the threshold, the previous generated hosts file is not replaced. The list is refreshed by GitHub Actions daily and on manual workflow dispatch.

### Important: large-list trade-offs

A million-entry hosts file is very large compared with normal Android hosts files. It can increase module ZIP size, boot-time processing, resolver memory use, and app/network lookup overhead. The aggressive 1Hosts Xtra source may also cause false positives and break legitimate app features. If the phone becomes slow, apps show connectivity errors, or boot is affected, disable this module from recovery/KernelSU and use a smaller list. This release is not guaranteed to be suitable for every Android build.

Hosts files cannot represent wildcard rules. The builder accepts domain/hosts entries only; it does not pretend that one wildcard entry blocks every subdomain. Apps using their own DoH, hard-coded IPs, custom network stacks, or same-host ad delivery may bypass hosts filtering.

## User lists

- `/data/adb/stealth_adblock/whitelist.txt`: one domain per line; a domain and its subdomains are exempt.
- `/data/adb/stealth_adblock/custom_block.txt`: one additional domain per line.
- Root-shell status: `sh /data/adb/modules/stealth_adblock_ksu/stealthctl.sh status`.
- Check a domain: `sh /data/adb/modules/stealth_adblock_ksu/stealthctl.sh check example.com`.

Whitelist takes precedence over generated/custom blocks. Add only narrow exceptions when a required feature breaks.

## What apps can observe

There is no VPN interface, local proxy, notification, or app overlay. A network-aware app can still infer filtering from failed ad requests. The module does not spoof app integrity, hide root, patch apps, or defeat anti-cheat/anti-tamper checks.

## Build and test

Run `python3 -m unittest discover -s scripts -p 'test_*.py' -v`. A successful CI build verifies parser/tests and ZIP packaging; only on-device testing confirms behavior on a particular ROM and device.


## Release artifact and generated data

The million-domain hosts payload is generated during CI and included in the public ZIP release. It is intentionally not committed back into the source branch, avoiding very large generated-data commits and concurrent push conflicts. The release is the installable artifact; the repository keeps the source builder and tests.
