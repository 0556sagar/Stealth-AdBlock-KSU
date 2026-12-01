import sys
import urllib.request
import re
import os

# If fewer domains than this were collected, something went wrong (network error,
# a source returning an HTML page...). Fail the build instead of shipping a near-empty list.
MIN_DOMAINS = 50000

# Curated ad & tracker sources (excluding aggressive domains that trigger app-level anti-adblock checks)
BLOCKLIST_SOURCES = [
    "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts",
    "https://small.oisd.nl/domainswild",  # use https://big.oisd.nl/domainswild for a much bigger (slower) list
    "https://pgl.yoyo.org/adservers/serverlist.php?hostformat=hosts&showintro=0&mimetype=plaintext",
]

# Anti-Adblock Whitelist: Essential SDK handshake & integrity endpoints so apps don't detect adblock
ANTI_DETECT_WHITELIST = {
    "localhost",
    "localhost.localdomain",
    "local",
    "broadcasthost",
    "ip6-localhost",
    "ip6-loopback",
    "ip6-localnet",
    "ip6-mcastprefix",
    "ip6-allnodes",
    "ip6-allrouters",
    "ip6-allhosts",
    "0.0.0.0",
    # Connectivity & Captive Portal checks (prevents "No Internet / Adblock Detected" flags)
    "connectivitycheck.gstatic.com",
    "connectivitycheck.android.com",
    "clients3.google.com",
    "clients4.google.com",
    "www.gstatic.com",
    # App SDK config/handshake domains (allows ads to be skipped cleanly without triggering anti-adblock)
    "firebase-settings.crashlytics.com",
    "app-measurement.com",
    "fundingchoicesmessages.google.com",
    "imasdk.googleapis.com",
    "cdn.ampproject.org",
    "s.youtube.com",
    "video-stats.l.google.com",
}

# Accepts "0.0.0.0 domain", "127.0.0.1 domain", bare "domain" and wildcard "*.domain"
# (hosts files cannot do wildcards, so "*.domain" is reduced to "domain").
DOMAIN_REGEX = re.compile(r"^(?:0\.0\.0\.0|127\.0\.0\.1)?\s*(?:\*\.)?([a-zA-Z0-9.-]+\.[a-zA-Z]{2,})$")

def is_whitelisted(domain):
    """Exact match OR subdomain of a whitelisted entry (e.g. x.app-measurement.com)."""
    for w in ANTI_DETECT_WHITELIST:
        if domain == w or domain.endswith("." + w):
            return True
    return False

def fetch_domains():
    blocked = set()
    for url in BLOCKLIST_SOURCES:
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
            with urllib.request.urlopen(req, timeout=30) as resp:
                for raw_line in resp.read().decode("utf-8", errors="ignore").splitlines():
                    line = raw_line.split("#")[0].strip()
                    if not line or line.startswith("!"):
                        continue
                    if line.startswith("||") and line.endswith("^"):
                        domain = line[2:-1].lower()
                    else:
                        m = DOMAIN_REGEX.match(line)
                        domain = m.group(1).lower() if m else ""
                    if domain and not is_whitelisted(domain):
                        blocked.add(domain)
        except Exception as e:
            print(f"Failed to fetch {url}: {e}")
    return sorted(blocked)

def write_hosts(domains, output_path="hosts"):
    header = [
        "# Stealth AdBlock (Anti-Detect) Hosts File",
        "# Auto-generated with Anti-Adblock Detection Whitelist",
        "127.0.0.1 localhost",
        "::1 localhost",
        "::1 ip6-localhost",
        "::1 ip6-loopback",
        "",
    ]
    with open(output_path, "w", encoding="utf-8") as f:
        f.write("\n".join(header))
        for d in domains:
            f.write(f"0.0.0.0 {d}\n")
    print(f"Generated {output_path} with {len(domains)} blocked domains.")

if __name__ == "__main__":
    domains = fetch_domains()
    if len(domains) < MIN_DOMAINS:
        print(f"ERROR: only {len(domains)} domains collected (< {MIN_DOMAINS}); keeping the previous hosts file.")
        sys.exit(1)
    write_hosts(domains)
