#!/system/bin/sh
SKIPUNZIP=0

ui_print "*****************************************"
ui_print "   Stealth AdBlock (Anti-Detect)         "
ui_print "   For KernelSU Next & Magisk            "
ui_print "*****************************************"

ui_print "- Setting up systemless hosts..."
mkdir -p $MODPATH/system/etc

# Keep the pristine list as hosts.base; post-fs-data.sh rebuilds the live
# hosts file from it on every boot (applies your whitelist / custom blocks).
if [ -f "$MODPATH/hosts" ]; then
  mv -f "$MODPATH/hosts" "$MODPATH/hosts.base"
  cp -f "$MODPATH/hosts.base" "$MODPATH/system/etc/hosts"
fi

mkdir -p /data/adb/stealth_adblock
[ -f /data/adb/stealth_adblock/whitelist.txt ] || \
  printf '# One domain per line. Listed domains (and their subdomains) are never blocked.\n# Add a domain here if an app says "ad blocker detected" or stops working.\n' \
  > /data/adb/stealth_adblock/whitelist.txt
[ -f /data/adb/stealth_adblock/custom_block.txt ] || \
  printf '# One domain per line. Extra domains to block.\n' \
  > /data/adb/stealth_adblock/custom_block.txt

set_perm_recursive $MODPATH 0 0 0755 0644
set_perm $MODPATH/service.sh 0 0 0755
set_perm $MODPATH/post-fs-data.sh 0 0 0755

ui_print "- Whitelist file: /data/adb/stealth_adblock/whitelist.txt"
ui_print "- Installation complete! Reboot to apply."
