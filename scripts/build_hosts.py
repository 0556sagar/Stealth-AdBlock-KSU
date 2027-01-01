#!/usr/bin/env python3
"""Build a validated, system-hosts-compatible ad/tracker blocklist.

No VPN, proxy, app instrumentation, root-hiding, or anti-cheat behavior is used.
The only default exemptions are Android connectivity checks to avoid false
"offline" state; ad SDK and ad-serving domains remain eligible for blocking.
"""
from __future__ import annotations

import os
import re
import sys
import tempfile
import urllib.request
from pathlib import Path

MIN_DOMAINS = 50_000
MIN_SOURCE_DOMAINS = 500
MIN_HEALTHY_SOURCES = 2
BLOCKLIST_SOURCES = [
    "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts",
    "https://small.oisd.nl/domainswild",
    "https://pgl.yoyo.org/adservers/serverlist.php?hostformat=hosts&showintro=0&mimetype=plaintext",
]

# These are OS network-state probes, not advertising SDK endpoints.
# Keep this list deliberately small; do not whitelist ad SDKs or measurement hosts.
DEFAULT_ALLOWLIST = {
    "connectivitycheck.gstatic.com",
    "connectivitycheck.android.com",
    "clients3.google.com",
    "clients4.google.com",
    "www.gstatic.com",
}
DOMAIN_LABEL = re.compile(r"^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$")
HOSTS_LINE = re.compile(r"^(?:0\\.0\\.0\\.0|127\\.0\\.0\\.1|\\:\\:)?\\s*([a-z0-9.-]+)$", re.I)


def valid_domain(domain: str) -> bool:
    """Return True only for syntactically valid DNS hostnames."""
    domain = domain.lower().rstrip(".")
    if not domain or len(domain) > 253 or "." not in domain:
        return False
    labels = domain.split(".")
    return all(1 <= len(label) <= 63 and DOMAIN_LABEL.fullmatch(label) for label in labels)


def is_allowlisted(domain: str, allowlist=DEFAULT_ALLOWLIST) -> bool:
    return any(domain == item or domain.endswith("." + item) for item in allowlist)


def parse_line(raw_line: str) -> str | None:
    """Parse hosts entries and simple Adblock-style domain rules."""
    line = raw_line.split("#", 1)[0].strip().lower()
    if not line or line.startswith(("!", "@@", "[")):
        return None

    if line.startswith("||"):
        rule = line[2:].split("^", 1)[0].split("$", 1)[0]
        rule = rule.removeprefix("*.").rstrip(".")
        return rule if valid_domain(rule) else None

    fields = line.split()
    if len(fields) == 1:
        candidate = fields[0].removeprefix("*.").rstrip(".")
    elif len(fields) >= 2 and fields[0] in {"0.0.0.0", "127.0.0.1", "::"}:
        candidate = fields[1].removeprefix("*.").rstrip(".")
    else:
        return None

    return candidate if valid_domain(candidate) else None


def fetch_domains() -> set[str]:
    collected: set[str] = set()
    healthy_sources = 0
    failures: list[str] = []

    for url in BLOCKLIST_SOURCES:
        source_domains: set[str] = set()
        try:
            request = urllib.request.Request(
                url, headers={"User-Agent": "Stealth-AdBlock-HostsBuilder/2.0"}
            )
            with urllib.request.urlopen(request, timeout=45) as response:
                if response.status != 200:
                    raise RuntimeError(f"HTTP {response.status}")
                payload = response.read(32 * 1024 * 1024 + 1)
            if len(payload) > 32 * 1024 * 1024:
                raise RuntimeError("source exceeded 32 MiB safety limit")
            for raw in payload.decode("utf-8", errors="replace").splitlines():
                domain = parse_line(raw)
                if domain and not is_allowlisted(domain):
                    source_domains.add(domain)
            if len(source_domains) < MIN_SOURCE_DOMAINS:
                raise RuntimeError(
                    f"only {len(source_domains)} valid domains (minimum {MIN_SOURCE_DOMAINS})"
                )
            healthy_sources += 1
            collected.update(source_domains)
            print(f"OK {url}: {len(source_domains)} unique domains")
        except Exception as exc:
            failures.append(f"{url}: {exc}")
            print(f"WARN {url}: {exc}", file=sys.stderr)

    if failures:
        print(f"Source failures: {len(failures)}", file=sys.stderr)
    if healthy_sources < MIN_HEALTHY_SOURCES:
        raise RuntimeError(
            f"only {healthy_sources} healthy sources; need {MIN_HEALTHY_SOURCES}"
        )
    if len(collected) < MIN_DOMAINS:
        raise RuntimeError(
            f"only {len(collected)} unique domains; need {MIN_DOMAINS}"
        )
    return collected


def write_hosts(domains: set[str], output_path: str = "hosts") -> None:
    """Write to a temporary file and atomically replace the previous list."""
    target = Path(output_path)
    target.parent.mkdir(parents=True, exist_ok=True)
    fd, temp_name = tempfile.mkstemp(prefix=target.name + ".", dir=str(target.parent))
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as stream:
            stream.write(
                "# Stealth AdBlock - validated systemless hosts list\n"
                "# Generated from multiple public ad/tracker sources.\n"
                "# OS connectivity probes are exempt; ad SDK domains are not.\n"
                "127.0.0.1 localhost\n"
                "::1 localhost\n"
                "::1 ip6-localhost\n"
                "::1 ip6-loopback\n"
            )
            for domain in sorted(domains):
                if valid_domain(domain) and not is_allowlisted(domain):
                    stream.write(f"0.0.0.0 {domain}\n")
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(temp_name, target)
    except Exception:
        try:
            os.unlink(temp_name)
        except OSError:
            pass
        raise
    print(f"Generated {target} with {len(domains)} validated domains.")


if __name__ == "__main__":
    try:
        write_hosts(fetch_domains())
    except Exception as error:
        print(f"ERROR: {error}; previous hosts file was not replaced.", file=sys.stderr)
        sys.exit(1)
