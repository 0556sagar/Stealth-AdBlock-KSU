#!/system/bin/sh
SKIPUNZIP=0

ui_print "*****************************************"
ui_print "   Stealth AdBlock (Anti-Detect)         "
ui_print "   For KernelSU Next & Magisk            "
ui_print "*****************************************"

ui_print "- Setting up systemless hosts..."
mkdir -p $MODPATH/system/etc

if [ -f "$MODPATH/hosts" ]; then
  mv -f "$MODPATH/hosts" "$MODPATH/system/etc/hosts"
fi

set_perm_recursive $MODPATH 0 0 0755 0644
set_perm $MODPATH/service.sh 0 0 0755
set_perm $MODPATH/post-fs-data.sh 0 0 0755

ui_print "- Installation complete! Reboot to apply."
