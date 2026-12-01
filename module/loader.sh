#!/system/bin/sh
# Droidspaces LKM loader for OnePlus 16 (PYB110), kernel 6.18.21-4k.
#
# The four modules are loaded with /system/bin/insmod (or the first insmod
# found in PATH). Loading is idempotent. A failure is logged and the next
# module is still attempted: macvlan / ip6table_nat are optional, and the
# device must remain bootable even if one of them is rejected.
#
# This script is invoked by post-fs-data.sh, late-load.sh, service.sh and
# webui-api.sh with a stage name as $1.

STAGE="${1:-manual}"
MODDIR=${0%/*}
[ "$MODDIR" = "$0" ] && MODDIR=.
KODIR="$MODDIR/ko"
INSMOD=/system/bin/insmod
[ -x "$INSMOD" ] || INSMOD=$(command -v insmod 2>/dev/null)

mkdir -p /data/adb 2>/dev/null

# Config and state live outside the module directory and survive updates.
if [ -r "$MODDIR/toml.sh" ]; then
    . "$MODDIR/toml.sh"
    toml_ensure
else
    CONFIG_DIR=/data/adb/droidspaces-lkm
    CONFIG_FILE=$CONFIG_DIR/config.toml
fi
CONFIG_DIR=${CONFIG_DIR:-/data/adb/droidspaces-lkm}
mkdir -p "$CONFIG_DIR" 2>/dev/null
LOG=$CONFIG_DIR/droidspaces_lkm.log
STATUS=$CONFIG_DIR/droidspaces_lkm.status

# Move state written by older versions out of /data/adb.
if [ -f /data/adb/droidspaces_lkm.log ]; then
    [ -f "$LOG" ] && rm -f /data/adb/droidspaces_lkm.log || mv -f /data/adb/droidspaces_lkm.log "$LOG"
fi
if [ -f /data/adb/droidspaces_lkm.status ]; then
    [ -f "$STATUS" ] && rm -f /data/adb/droidspaces_lkm.status || mv -f /data/adb/droidspaces_lkm.status "$STATUS"
fi

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S' 2>/dev/null)] [$STAGE] $*" >> "$LOG"
}

# Rotate at 256 KiB. Do not truncate while another stage may be writing.
if [ -f "$LOG" ] && [ "$(wc -c < "$LOG" 2>/dev/null | tr -d ' ')" -gt 262144 ]; then
    mv -f "$LOG" "$LOG.old" 2>/dev/null
fi

AUTOLOAD=$(toml_get autoload 0 2>/dev/null || printf 0)
ALLOW_ANY_KERNEL=$(toml_get allow_any_kernel 0 2>/dev/null || printf 0)
ALLOW_ANY_DEVICE=$(toml_get allow_any_device 0 2>/dev/null || printf 0)
USERNS_ANY=$(toml_get userns_any 1 2>/dev/null || printf 1)
DEVTPFS_PROBE=$(toml_get devtmpfs_probe 2 2>/dev/null || printf 2)
DEVTPFS_HOOK=$(toml_get devtmpfs_hook 0 2>/dev/null || printf 0)

KREL=$(uname -r 2>/dev/null)
DEVICE="$(getprop ro.product.device 2>/dev/null) $(getprop ro.product.model 2>/dev/null)"

log "start kernel=$KREL stage=$STAGE"
log "device=$DEVICE"

# First install is intentionally manual: the user taps Load modules in the
# WebUI once and watches the phone before enabling boot autoload.
if [ "$AUTOLOAD" != "1" ] && [ "$STAGE" != "webui" ]; then
    log "skip: AUTOLOAD=0 (manual WebUI only)"
    exit 0
fi

if [ ! -d "$KODIR" ]; then
    log "skip: $KODIR missing"
    exit 0
fi
if [ -z "$INSMOD" ]; then
    log "skip: no insmod binary"
    exit 0
fi

# Kernel guard. The port targets the 6.18.21 vendor kernel; KMI-compatible
# 6.18.21+ kernels can be allowed explicitly with allow_any_kernel = true.
case "$KREL" in
    6.18.21-*|6.18.21) ;;
    *)
        if [ "$ALLOW_ANY_KERNEL" != "1" ]; then
            log "skip: unsupported kernel $KREL (set allow_any_kernel = true to override)"
            exit 0
        fi
        log "WARN: kernel $KREL allowed by config"
        ;;
esac

# Device guard. ro.product.device/model can differ after a ROM rename, so
# this is a warning unless the user has explicitly allowed any device.
case "$DEVICE" in
    *PYB110*|*"OnePlus 16"*) ;;
    *)
        if [ "$ALLOW_ANY_DEVICE" != "1" ]; then
            log "skip: device is not PYB110 ($DEVICE); set allow_any_device = true to override"
            exit 0
        fi
        log "WARN: device $DEVICE allowed by config"
        ;;
esac

check_sum() {
    _ko="$1"
    _name="$2"
    [ -r "$MODDIR/checksums.txt" ] || return 0
    _want=$(awk -v f="ko/$_name.ko" '$2 == f { print $1; exit }' "$MODDIR/checksums.txt")
    [ -n "$_want" ] || return 0

    if command -v sha256sum >/dev/null 2>&1; then
        _got=$(sha256sum "$_ko" 2>/dev/null | awk '{print $1}')
    elif command -v toybox >/dev/null 2>&1; then
        _got=$(toybox sha256sum "$_ko" 2>/dev/null | awk '{print $1}')
    else
        return 0
    fi
    if [ "$_got" != "$_want" ]; then
        log "FAIL: $_name.ko checksum mismatch (got ${_got:-none})"
        return 1
    fi
    return 0
}

check_vermagic() {
    _ko="$1"
    grep -aq 'vermagic=6.18.21' "$_ko" 2>/dev/null
}

load() {
    _name="$1"
    shift
    _ko="$KODIR/$_name.ko"

    if grep -q "^$_name " /proc/modules 2>/dev/null; then
        log "$_name already loaded"
        return 0
    fi
    if [ ! -f "$_ko" ]; then
        log "$_name.ko missing"
        return 1
    fi
    if ! check_sum "$_ko" "$_name"; then
        return 1
    fi
    if ! check_vermagic "$_ko"; then
        log "FAIL: $_name.ko has no 6.18.21 vermagic"
        return 1
    fi

    _out=$("$INSMOD" "$_ko" "$@" 2>&1)
    _rc=$?
    if [ "$_rc" -eq 0 ]; then
        log "$_name loaded"
        return 0
    fi

    log "$_name insmod failed rc=$_rc: $_out"
    # The kernel log names the actual missing symbol; keep it in our log so
    # the user does not have to guess from "unknown symbol in module".
    dmesg 2>/dev/null | grep -E 'Unknown symbol|disagrees about version|CFI failure|invalid module format' \
        | tail -n 3 | while IFS= read -r _line; do
            log "  [kernel] $_line"
        done
    return 1
}

# Build the misc parameter list explicitly. devtmpfs_hook=0 keeps the
# device_add/device_del hooks off; probe mode is configurable because the
# normal mode modifies kernel text and is the riskiest part of this port.
MISC_PARAMS="devtmpfs=1 userns_any=$USERNS_ANY devtmpfs_probe=$DEVTPFS_PROBE"
[ -n "$DEVTPFS_HOOK" ] && MISC_PARAMS="$MISC_PARAMS devtmpfs_hook=$DEVTPFS_HOOK"

load droid_lkm
load macvlan
load ip6table_nat
# shellcheck disable=SC2086
load droid_lkm_misc $MISC_PARAMS

LOADED=0
for _m in droid_lkm macvlan ip6table_nat droid_lkm_misc; do
    if grep -q "^$_m " /proc/modules 2>/dev/null; then
        LOADED=$((LOADED + 1))
    fi
done

DEVTMPFS=no
if grep -q 'devtmpfs' /proc/filesystems 2>/dev/null; then
    DEVTMPFS=yes
fi

if [ "$LOADED" -eq 4 ] && [ "$DEVTMPFS" = yes ]; then
    STATUS_WORD=ok
elif [ "$LOADED" -gt 0 ]; then
    STATUS_WORD=partial
else
    STATUS_WORD=failed
fi

if [ "$DEVTMPFS" = no ]; then
    log "WARN: droid_lkm_misc loaded but devtmpfs is not in /proc/filesystems"
    dmesg 2>/dev/null | grep -Ei 'droid_lkm_misc|devtmpfs' | tail -n 8 | while IFS= read -r _line; do
        log "  [kernel] $_line"
    done
fi

{
    echo "status=$STATUS_WORD"
    echo "loaded=$LOADED/4"
    echo "devtmpfs=$DEVTMPFS"
    echo "kernel=$KREL"
    echo "device=$DEVICE"
    echo "stage=$STAGE"
    echo "time=$(date '+%Y-%m-%d %H:%M:%S' 2>/dev/null)"
} > "$STATUS" 2>/dev/null

log "done loaded=$LOADED/4 devtmpfs=$DEVTMPFS status=$STATUS_WORD"
exit 0
