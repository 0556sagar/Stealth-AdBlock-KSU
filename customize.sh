#!/system/bin/sh
SKIPUNZIP=0

ui_print "*****************************************"
ui_print "   Stealth AdBlock (Anti-Detect)         "
ui_print "   For KernelSU Next & Magisk            "
ui_print "*****************************************"

ui_print "- Setting up systemless hosts..."
mkdir -p $MODPATH/system/etc

# Keep the pristine list as hosts.base; apply.sh rebuilds the live hosts file
# from it on every boot and whenever the WebUI saves.
if [ -f "$MODPATH/hosts" ]; then
  mv -f "$MODPATH/hosts" "$MODPATH/hosts.base"
  cp -f "$MODPATH/hosts.base" "$MODPATH/system/etc/hosts"
fi

mkdir -p /data/adb/stealth_adblock
[ -f /data/adb/stealth_adblock/whitelist.txt ] || \
  printf '# One domain per line. Listed domains (and their subdomains) are never blocked.\n' \
  > /data/adb/stealth_adblock/whitelist.txt
[ -f /data/adb/stealth_adblock/custom_block.txt ] || \
  printf '# One domain per line. Extra domains to block.\n' \
  > /data/adb/stealth_adblock/custom_block.txt

set_perm_recursive $MODPATH 0 0 0755 0644
for f in service.sh post-fs-data.sh uninstall.sh apply.sh stealthctl.sh; do
  set_perm $MODPATH/$f 0 0 0755
done
# the hosts file must keep the stock label so apps can read it
set_perm $MODPATH/system/etc/hosts 0 0 0644 u:object_r:system_file:s0

ui_print "- Edit lists from the module's WebUI (KernelSU) or in"
ui_print "  /data/adb/stealth_adblock/"
ui_print "- Installation complete! Reboot to apply."
