#!/system/bin/sh
# Helper for the WebUI (also usable from a root shell).
#   status | read wl|bl | write wl|bl <base64 list> | apply | check <domain>
MODDIR=${0%/*}
UDIR=${STEALTH_UDIR:-/data/adb/stealth_adblock}
OUT="$MODDIR/system/etc/hosts"
LIVE=${STEALTH_LIVE:-/system/etc/hosts}
DOM_RE='^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$'

list_file() {
  case "$1" in
    wl) echo "$UDIR/whitelist.txt" ;;
    bl) echo "$UDIR/custom_block.txt" ;;
    *)  echo "list must be wl or bl" >&2; exit 2 ;;
  esac
}

# stdin -> unique, valid, lower-case domains (one per line)
sanitize() {
  sed 's/#.*//' | tr 'A-Z' 'a-z' | tr -s ' \t\r' '\n' | grep -E "$DOM_RE" | sort -u
}

b64d() {
  if command -v base64 >/dev/null 2>&1; then base64 -d; else busybox base64 -d; fi
}

case "$1" in
  status)
    live=$(grep -c '^0\.0\.0\.0 ' "$LIVE" 2>/dev/null)
    built=$(grep -c '^0\.0\.0\.0 ' "$OUT" 2>/dev/null)
    dis=0; [ -f "$MODDIR/disable" ] && dis=1
    echo "${live:-0} ${built:-0} $dis"
    ;;
  read)
    f=$(list_file "$2") || exit $?
    [ -f "$f" ] && sanitize < "$f"
    exit 0
    ;;
  write)
    f=$(list_file "$2") || exit $?
    mkdir -p "$UDIR"
    dec=$(printf '%s' "$3" | b64d 2>/dev/null) || { echo "could not decode list" >&2; exit 1; }
    {
      echo "# Managed by Stealth AdBlock WebUI - one domain per line"
      printf '%s\n' "$dec" | sanitize
    } > "$f.tmp" && mv -f "$f.tmp" "$f"
    ;;
  apply)
    sh "$MODDIR/apply.sh" flush
    ;;
  check)
    d=$(printf '%s' "$2" | tr 'A-Z' 'a-z')
    printf '%s\n' "$d" | grep -qE "$DOM_RE" || { echo invalid; exit 3; }
    if grep -qxF "0.0.0.0 $d" "$LIVE" 2>/dev/null; then echo blocked; else echo allowed; fi
    ;;
  *)
    echo "usage: $0 status | read wl|bl | write wl|bl <base64> | apply | check <domain>" >&2
    exit 2
    ;;
esac
