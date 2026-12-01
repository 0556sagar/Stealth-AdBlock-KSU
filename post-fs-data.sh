#!/system/bin/sh
# Runs before the module overlay is mounted: rebuild the live hosts file.
MODDIR=${0%/*}
sh "$MODDIR/apply.sh"
