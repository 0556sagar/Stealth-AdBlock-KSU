#!/system/bin/sh
# Runs before the module overlay is mounted: rebuild the live hosts file from
# hosts.base, applying the user's whitelist and custom blocks.
MODDIR=${0%/*}
BASE="$MODDIR/hosts.base"
OUT="$MODDIR/system/etc/hosts"
UDIR=/data/adb/stealth_adblock

[ -f "$BASE" ] || exit 0
mkdir -p "$MODDIR/system/etc"

clean() { # strip comments, CR, spaces and blank lines
  sed 's/#.*//' "$1" 2>/dev/null | tr -d '\r ' | grep -v '^$'
}

clean "$UDIR/whitelist.txt" | sed 's/^/0.0.0.0 /' > "$UDIR/.wl_patterns"

if [ -s "$UDIR/.wl_patterns" ]; then
  grep -vxFf "$UDIR/.wl_patterns" "$BASE" > "$OUT.new"
else
  cp -f "$BASE" "$OUT.new"
fi

clean "$UDIR/custom_block.txt" | sed 's/^/0.0.0.0 /' >> "$OUT.new"

mv -f "$OUT.new" "$OUT"
chmod 644 "$OUT"
chown 0:0 "$OUT"
rm -f "$UDIR/.wl_patterns"
