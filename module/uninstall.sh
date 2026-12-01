#!/system/bin/sh
# Do not rmmod: droid_lkm pins itself and devtmpfs holds references. Unloading
# a live namespace shim can dereference freed kernel objects. A reboot is the
# only safe removal path.
echo "droidspaces_lkm: KOs left in place; reboot to unload." >> /data/adb/droidspaces-lkm/droidspaces_lkm.log 2>/dev/null
exit 0
