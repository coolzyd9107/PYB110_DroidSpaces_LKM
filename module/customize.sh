#!/system/bin/sh
# KernelSU installer hook. Runs before the module directory is finalized.
# Keep this script conservative: an install must never reboot or load a KO.

SKIPUNZIP=0

ui_print " "
ui_print "****************************************"
ui_print "  Droidspaces LKM for PYB110 (6.18.21)"
ui_print "****************************************"
ui_print " "

case "$(uname -m 2>/dev/null)" in
    aarch64|arm64) ;;
    *)
        ui_print "! This package contains arm64 modules only."
        abort "  unsupported architecture: $(uname -m 2>/dev/null)"
        ;;
esac

KREL=$(uname -r 2>/dev/null)
ui_print "- Kernel: $KREL"
case "$KREL" in
    6.18.21-*|6.18.21) ;;
    *)
        ui_print "! Not the validated 6.18.21 kernel."
        ui_print "  The loader will refuse to load unless ALLOW_ANY_KERNEL=1"
        ui_print "  is set in /data/adb/modules/droidspaces_lkm/config."
        ;;
esac

DEVICE="$(getprop ro.product.device 2>/dev/null) $(getprop ro.product.model 2>/dev/null)"
ui_print "- Device: $DEVICE"
case "$DEVICE" in
    *PYB110*|*"OnePlus 16"*) ;;
    *)
        ui_print "! Device string does not contain PYB110."
        ui_print "  The loader will refuse unless ALLOW_ANY_DEVICE=1 is set."
        ;;
esac

ui_print "- Modules: droid_lkm / macvlan / ip6table_nat / droid_lkm_misc"
ui_print "- Autoload: OFF for the first install (safe default)"
ui_print "- Open the module WebUI and tap Load modules"
ui_print "- Then enable Load on boot in the WebUI and reboot"
ui_print "- Log: /data/adb/droidspaces_lkm.log"
ui_print " "
ui_print "  Reboot after installation. If the device bootloops, disable"
ui_print "  this module from a root shell or recovery; see README.md."
ui_print " "
