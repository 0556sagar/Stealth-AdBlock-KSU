#!/system/bin/sh
until [ "$(getprop sys.boot_completed)" = "1" ]; do
  sleep 5
done

# Flush the system resolver cache so the new hosts file takes effect cleanly.
ndc resolver flushdefaultif 2>/dev/null
