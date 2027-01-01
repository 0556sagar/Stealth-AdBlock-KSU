# Stealth AdBlock (Anti-Detect)

Systemless hosts-based ad/tracker blocker for **KernelSU Next** and **Magisk**. It does not create a VPN or proxy. The module provides a generated domain blocklist, a user whitelist/custom blocklist, and a KernelSU WebUI.

## Install and activate

1. Download the ZIP from [GitHub Releases](https://github.com/0556sagar/Stealth-AdBlock-KSU/releases/latest).
2. Install it in KernelSU Next or Magisk and reboot.
3. In KernelSU Next, open Modules → Stealth AdBlock → WebUI. On Magisk, manage the text files directly or use a compatible WebUI host.
4. Confirm the WebUI status says **Active**. If it reports **Mount inactive**, the generated payload exists but Android's live `/system/etc/hosts` does not match it; check that the module is enabled and that no other hosts module is overriding it.

## How it works

- GitHub Actions downloads StevenBlack, OISD small, and Yoyo sources and generates the packaged `hosts` file.
- The installer preserves that file as `hosts.base` and places the active payload under `system/etc/hosts`.
- At early boot, `apply.sh` combines the base list with user custom blocks, removes whitelisted domains and their subdomains, validates the result, and writes the payload in place.
- The WebUI stores user lists in `/data/adb/stealth_adblock/`; **Save & apply** rebuilds the payload and flushes the Android resolver cache.
- The CLI status now reports live blocked-domain count, generated count, disabled state, and whether the live hosts file exactly matches the module payload.

## User lists

- `/data/adb/stealth_adblock/whitelist.txt`: one domain per line. A listed domain and its subdomains are exempt.
- `/data/adb/stealth_adblock/custom_block.txt`: one additional domain per line.
- Root-shell diagnostics: `sh /data/adb/modules/stealth_adblock_ksu/stealthctl.sh status`.
- Check a domain: `sh /data/adb/modules/stealth_adblock_ksu/stealthctl.sh check doubleclick.net`.

## Important limitations

Hosts blocking is system-wide only for apps that use Android's normal hostname resolver and respect the system hosts file. It cannot guarantee blocking in every app:

1. Apps using their own DNS-over-HTTPS resolver, hard-coded IP addresses, or custom network stacks may bypass hosts.
2. YouTube and other services that deliver ads from the same domains as content cannot be reliably filtered with a hosts file.
3. Hosts blocking cannot hide page elements or defeat JavaScript/DOM anti-adblock detection. Use a browser content blocker such as uBlock Origin for web-page cosmetic filtering.
4. A whitelist entry intentionally allows that domain and all its subdomains; use it sparingly.
5. Conflicting root modules that replace or mount `/system/etc/hosts` can override this module. Only one hosts-provider module should manage that path.

A successful ZIP build verifies packaging and scripts, not ad blocking on a particular phone/network. Verify the WebUI's **Active** state and test known blocklisted domains on the device.
