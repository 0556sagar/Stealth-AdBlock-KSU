#!/system/bin/sh
# Rebuilds the live hosts file from hosts.base + user whitelist / custom blocks.
# Used at boot (post-fs-data.sh) and by the WebUI (stealthctl.sh apply).
#   sh apply.sh          -> rebuild only
#   sh apply.sh flush    -> rebuild and flush the DNS resolver cache
MODDIR=${0%/*}
UDIR=${STEALTH_UDIR:-/data/adb/stealth_adblock}
BASE="$MODDIR/hosts.base"
OUT="$MODDIR/system/etc/hosts"
TMP="$UDIR/.hosts.tmp"
DOM_RE='^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$'

[ -f "$BASE" ] || { echo "hosts.base missing" >&2; exit 1; }
mkdir -p "$UDIR" "$MODDIR/system/etc"
[ -f "$UDIR/whitelist.txt" ] || : > "$UDIR/whitelist.txt"
[ -f "$UDIR/custom_block.txt" ] || : > "$UDIR/custom_block.txt"

# comments/blank lines removed, lower-cased, only valid domain characters kept
clean() {
  sed 's/#.*//' "$1" 2>/dev/null | tr 'A-Z' 'a-z' | tr -s ' \t\r' '\n' | grep -E "$DOM_RE"
}

# whitelist -> one regex: "<domain>" and every "<sub>.<domain>" is removed
WL=$(clean "$UDIR/whitelist.txt" | sed 's/\./\\./g' | tr '\n' '|' | sed 's/|$//')

{
  cat "$BASE"
  clean "$UDIR/custom_block.txt" | sed 's/^/0.0.0.0 /'
} | if [ -n "$WL" ]; then
  grep -vE "^0\.0\.0\.0 ([^ ]+\.)?($WL)\$"
else
  cat
fi > "$TMP"

# never install an empty / broken list
if [ "$(wc -l < "$TMP")" -lt 10 ]; then
  rm -f "$TMP"
  echo "refusing to install a near-empty hosts file" >&2
  exit 1
fi

# overwrite IN PLACE (same inode) so the existing mount keeps seeing the update
cat "$TMP" > "$OUT"
rm -f "$TMP"
chmod 644 "$OUT" 2>/dev/null
chown 0:0 "$OUT" 2>/dev/null
# apps must be allowed to read it: same SELinux label as the stock hosts file
chcon u:object_r:system_file:s0 "$OUT" 2>/dev/null

[ "$1" = "flush" ] && ndc resolver flushdefaultif 2>/dev/null
exit 0
