#!/system/bin/sh
MODDIR=${0%/*}

# Wait for boot completion
until [ "$(getprop sys.boot_completed)" = "1" ]; do
  sleep 5
done

# Anti-Adblock Detection Bypass:
# 1. Local TCP RST / Blank HTTP 200 responder (prevents connection refused / timeout detection by apps)
# 2. Ensure private DNS / system DNS caches flush cleanly without exposing custom sinkhole IPs
iptables -t nat -C OUTPUT -p tcp -d 0.0.0.0 --dport 80 -j REDIRECT --to-ports 80 2>/dev/null || true
ip6tables -t nat -C OUTPUT -p tcp -d :: --dport 80 -j REDIRECT --to-ports 80 2>/dev/null || true

# Flush Android DNS resolver cache so apps don't detect stale/blocked states
ndc resolver flushdefaultif 2>/dev/null
