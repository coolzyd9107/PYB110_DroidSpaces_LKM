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
        ui_print "  The loader will refuse to load unless allow_any_kernel = true"
        ui_print "  is set in /data/adb/droidspaces-lkm/config.toml."
        ;;
esac

DEVICE="$(getprop ro.product.device 2>/dev/null) $(getprop ro.product.model 2>/dev/null)"
ui_print "- Device: $DEVICE"
case "$DEVICE" in
    *PYB110*|*"OnePlus 16"*) ;;
    *)
        ui_print "! Device string does not contain PYB110."
        ui_print "  The loader will refuse unless allow_any_device = true is set."
        ;;
esac

ui_print "- Modules: droid_lkm / macvlan / ip6table_nat / droid_lkm_misc"
ui_print "- Autoload: OFF for the first install (safe default)"
ui_print "- Open the module WebUI and tap Load modules"
ui_print "- Then enable Load on boot in the WebUI and reboot"
# Runtime config is stored outside module/ so updates cannot overwrite it.
CONFIG_DIR=/data/adb/droidspaces-lkm
CONFIG_FILE=$CONFIG_DIR/config.toml
OLD_CONFIG=/data/adb/modules/droidspaces_lkm/config
mkdir -p "$CONFIG_DIR" 2>/dev/null
if [ ! -f "$CONFIG_FILE" ]; then
    if [ -f "$OLD_CONFIG" ] && [ -r "${MODPATH:-.}/toml.sh" ]; then
        # One-time conversion of the old module-local key=value config.
        MODDIR=/data/adb/modules/droidspaces_lkm
        DEFAULT_CONFIG="${MODPATH:-.}/config.example.toml"
        . "${MODPATH:-.}/toml.sh"
        toml_ensure
    else
        cp -f "${MODPATH:-.}/config.example.toml" "$CONFIG_FILE" 2>/dev/null
    fi
fi
chmod 600 "$CONFIG_FILE" 2>/dev/null
ui_print "- Config: $CONFIG_FILE"
ui_print "- Config survives module updates"
ui_print "- Log: /data/adb/droidspaces-lkm/droidspaces_lkm.log"
ui_print " "
ui_print "  Reboot after installation. If the device bootloops, disable"
ui_print "  this module from a root shell or recovery; see README.md."
ui_print " "
