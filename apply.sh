#!/system/bin/sh
# Rebuild the module's systemless hosts payload from the generated base list
# plus user overrides. Whitelist matching is done as domain suffix matching,
# not by constructing a user-controlled regular expression.
MODDIR=${0%/*}
UDIR=${STEALTH_UDIR:-/data/adb/stealth_adblock}
BASE="$MODDIR/hosts.base"
OUT="$MODDIR/system/etc/hosts"
TMP="$UDIR/.hosts.tmp"
WL="$UDIR/.whitelist.clean"
DOM_RE='^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$'

[ -s "$BASE" ] || { echo "hosts.base missing or empty" >&2; exit 1; }
mkdir -p "$UDIR" "$MODDIR/system/etc" || exit 1
[ -f "$UDIR/whitelist.txt" ] || : > "$UDIR/whitelist.txt"
[ -f "$UDIR/custom_block.txt" ] || : > "$UDIR/custom_block.txt"

clean_domains() {
  sed 's/#.*//' "$1" 2>/dev/null |
    tr 'A-Z' 'a-z' |
    tr -s ' \t\r' '\n' |
    grep -E "$DOM_RE" |
    sort -u
}

clean_domains "$UDIR/whitelist.txt" > "$WL" || exit 1

# Parse both hosts-format and bare-domain input. A whitelist entry exempts
# itself and every subdomain; invalid lines and localhost aliases are ignored.
{
  cat "$BASE"
  clean_domains "$UDIR/custom_block.txt" | sed 's/^/0.0.0.0 /'
} | awk -v wlfile="$WL" '
  BEGIN {
    while ((getline w < wlfile) > 0) {
      w=tolower(w)
      if (w != "") allow[w]=1
    }
    close(wlfile)
  }
  function exempt(d, w) {
    for (w in allow) {
      if (d == w || (length(d) > length(w) &&
          substr(d, length(d)-length(w), length(w)+1) == "." w)) return 1
    }
    return 0
  }
  {
    if ($0 ~ /^[[:space:]]*#/ || NF < 2) next
    ip=$1
    d=tolower($2)
    if (ip != "0.0.0.0" && ip != "127.0.0.1" && ip != "::") next
    if (d !~ /^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$/) next
    if (d == "localhost" || d == "localhost.localdomain" ||
        d == "ip6-localhost" || d == "ip6-loopback") next
    if (exempt(d)) next
    if (!seen[d]++) print "0.0.0.0 " d
  }
' > "$TMP" || { rm -f "$TMP" "$WL"; echo "hosts processing failed" >&2; exit 1; }

COUNT=$(grep -c '^0\.0\.0\.0 ' "$TMP" 2>/dev/null)
if [ "${COUNT:-0}" -lt 1000 ]; then
  rm -f "$TMP" "$WL"
  echo "refusing to install an incomplete hosts file ($COUNT blocked domains)" >&2
  exit 1
fi

# Keep the stock local hostname mappings, then append the filtered blocklist.
{
  printf '127.0.0.1 localhost\n::1 localhost\n::1 ip6-localhost\n::1 ip6-loopback\n'
  cat "$TMP"
} > "$TMP.final" || { rm -f "$TMP" "$WL" "$TMP.final"; exit 1; }

# Write in place so an already-established systemless bind/magic mount sees
# the new contents without replacing the mounted inode.
cat "$TMP.final" > "$OUT" || { rm -f "$TMP" "$WL" "$TMP.final"; echo "could not write module hosts payload" >&2; exit 1; }
chmod 0644 "$OUT" 2>/dev/null
chown 0:0 "$OUT" 2>/dev/null
chcon u:object_r:system_file:s0 "$OUT" 2>/dev/null
rm -f "$TMP" "$WL" "$TMP.final"

[ "$1" = "flush" ] && {
  ndc resolver flushdefaultif 2>/dev/null ||
    ndc resolver flushif wlan0 2>/dev/null
}
exit 0
