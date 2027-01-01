#!/system/bin/sh
# Runs during early boot. Build the payload before Android starts app processes.
MODDIR=${0%/*}
if ! sh "$MODDIR/apply.sh"; then
  echo "Stealth AdBlock: hosts rebuild failed; leaving previous payload untouched" >&2
  exit 1
fi
