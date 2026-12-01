#!/system/bin/sh
# Read-only diagnostic for the PYB110 Droidspaces port.
# Run as root:
#   su -c 'sh /data/adb/modules/droidspaces_lkm/verify.sh'
# It does not load, unload or modify anything.

MODDIR=${0%/*}
[ "$MODDIR" = "$0" ] && MODDIR=.
STATE_DIR=/data/adb/droidspaces-lkm
mkdir -p "$STATE_DIR" 2>/dev/null
OUT=$STATE_DIR/droidspaces_lkm.verify.txt
LOG=$STATE_DIR/droidspaces_lkm.log
[ -f /data/adb/droidspaces_lkm.verify.txt ] && [ ! -f "$OUT" ] && mv -f /data/adb/droidspaces_lkm.verify.txt "$OUT" 2>/dev/null

{
echo "=== identity ==="
echo "date    : $(date 2>/dev/null)"
echo "uid     : $(id 2>/dev/null)"
echo "kernel  : $(uname -r 2>/dev/null)"
echo "arch    : $(uname -m 2>/dev/null)"
echo "device  : $(getprop ro.product.device 2>/dev/null) / $(getprop ro.product.model 2>/dev/null)"
echo "build   : $(getprop ro.build.display.id 2>/dev/null)"
echo "android : $(getprop ro.build.version.release 2>/dev/null) (sdk $(getprop ro.build.version.sdk 2>/dev/null), first_api $(getprop ro.board.first_api_level 2>/dev/null))"
echo "selinux : $(getenforce 2>/dev/null)"
echo

echo "=== module files ==="
ls -l "$MODDIR/ko" 2>/dev/null
if command -v sha256sum >/dev/null 2>&1; then
    ( cd "$MODDIR" && sha256sum -c checksums.txt 2>&1 )
elif command -v toybox >/dev/null 2>&1; then
    ( cd "$MODDIR" && toybox sha256sum -c checksums.txt 2>&1 )
fi
echo

echo "=== runtime config ==="
echo "/data/adb/droidspaces-lkm/config.toml"
cat /data/adb/droidspaces-lkm/config.toml 2>/dev/null || echo "(missing)"
echo

echo "=== loaded modules ==="
grep -E '^(droid_lkm|droid_lkm_misc|macvlan|ip6table_nat) ' /proc/modules 2>/dev/null \
    || echo "(none)"
echo

echo "=== devtmpfs ==="
grep 'devtmpfs' /proc/filesystems 2>/dev/null || echo "(not registered)"
echo

echo "=== namespace entries ==="
ls -l /proc/self/ns 2>/dev/null
echo

echo "=== unshare probes ==="
if command -v unshare >/dev/null 2>&1; then
    unshare -U true 2>&1; echo "unshare -U rc=$?"
    unshare -p -f true 2>&1; echo "unshare -p -f rc=$?"
else
    echo "(unshare not available)"
fi
echo

echo "=== relevant kernel config ==="
if [ -r /proc/config.gz ]; then
    zcat /proc/config.gz 2>/dev/null | grep -E '^CONFIG_(PID_NS|IPC_NS|USER_NS|UTS_NS|SYSVIPC|POSIX_MQUEUE|DEVTMPFS|MACVLAN|IP6_NF_NAT|CGROUP_PIDS|CFS_BANDWIDTH|MODULES|MODVERSIONS|MODULE_SIG_FORCE|CFI|KCFI)=' \
        || echo "(none matched)"
else
    echo "/proc/config.gz not readable"
fi
echo

echo "=== droidspaces check ==="
DSP=""
for p in /data/local/Droidspaces/bin/droidspaces \
         /data/adb/modules/droidspaces/system/bin/droidspaces; do
    [ -x "$p" ] && { DSP="$p"; break; }
done
[ -z "$DSP" ] && DSP=$(command -v droidspaces 2>/dev/null)
if [ -n "$DSP" ]; then
    if command -v timeout >/dev/null 2>&1; then
        timeout 40 "$DSP" check 2>&1
    else
        "$DSP" check 2>&1
    fi
else
    echo "(droidspaces binary not found)"
fi
echo

echo "=== kernel messages ==="
dmesg 2>/dev/null | grep -Ei 'droid_lkm|Droidspaces|Unknown symbol|CFI failure|invalid module' | tail -n 40
echo

echo "=== loader log ==="
tail -n 60 "$LOG" 2>/dev/null
} > "$OUT" 2>&1

echo "written: $OUT"
echo "copy it out with:"
echo "  su -c 'cp $OUT /sdcard/Download/droidspaces_lkm.verify.txt'"
