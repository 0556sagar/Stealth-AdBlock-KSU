#!/system/bin/sh
MODDIR=${0%/*}

# Bind mount hosts early to prevent DNS leaks and hide mount traces where supported
if [ -f "$MODDIR/system/etc/hosts" ]; then
  chmod 644 "$MODDIR/system/etc/hosts"
  chown 0:0 "$MODDIR/system/etc/hosts"
fi
