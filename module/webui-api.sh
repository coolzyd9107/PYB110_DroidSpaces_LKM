#!/system/bin/sh
# WebUI backend for the PYB110 Droidspaces LKM module.
# Every command is a fixed verb; the only values accepted from JS are the
# allowlisted config keys and their enumerated values.

MODDIR=${0%/*}
[ "$MODDIR" = "$0" ] && MODDIR=.
SH=/system/bin/sh
[ -x "$SH" ] || SH=sh
# Live config: /data/adb/droidspaces-lkm/config.toml, outside module/.
if [ -r "$MODDIR/toml.sh" ]; then
    . "$MODDIR/toml.sh"
    toml_ensure
else
    CONFIG_FILE=/data/adb/droidspaces-lkm/config.toml
fi
CONFIG_DIR=${CONFIG_DIR:-/data/adb/droidspaces-lkm}
mkdir -p "$CONFIG_DIR" 2>/dev/null
LOG=$CONFIG_DIR/droidspaces_lkm.log
STATUS_FILE=$CONFIG_DIR/droidspaces_lkm.status

# Move state written by older versions out of /data/adb.
if [ -f /data/adb/droidspaces_lkm.log ]; then
    if [ -f "$LOG" ]; then rm -f /data/adb/droidspaces_lkm.log; else mv -f /data/adb/droidspaces_lkm.log "$LOG"; fi
fi
if [ -f /data/adb/droidspaces_lkm.status ]; then
    if [ -f "$STATUS_FILE" ]; then rm -f /data/adb/droidspaces_lkm.status; else mv -f /data/adb/droidspaces_lkm.status "$STATUS_FILE"; fi
fi

TOTAL=4
MODULES="droid_lkm macvlan ip6table_nat droid_lkm_misc"

kv() {
    printf '%s=%s\n' "$1" "$2"
}

loaded_list() {
    _l=""
    for _m in $MODULES; do
        if grep -q "^$_m " /proc/modules 2>/dev/null; then
            _l="$_l $_m"
        fi
    done
    printf '%s' "${_l# }"
}

loaded_count() {
    _c=0
    for _m in $MODULES; do
        grep -q "^$_m " /proc/modules 2>/dev/null && _c=$((_c + 1))
    done
    printf '%s' "$_c"
}

devtmpfs_ok() {
    grep -q 'devtmpfs' /proc/filesystems 2>/dev/null && printf 1 || printf 0
}

target_kernel() {
    case "$(uname -r 2>/dev/null)" in
        6.18.21-*|6.18.21) printf 1 ;;
        *) printf 0 ;;
    esac
}

target_device() {
    case "$(getprop ro.product.device 2>/dev/null) $(getprop ro.product.model 2>/dev/null)" in
        *PYB110*|*"OnePlus 16"*) printf 1 ;;
        *) printf 0 ;;
    esac
}

find_dsp() {
    for p in /data/local/Droidspaces/bin/droidspaces \
             /data/adb/modules/droidspaces/system/bin/droidspaces; do
        [ -x "$p" ] && { printf '%s' "$p"; return 0; }
    done
    command -v droidspaces 2>/dev/null | head -n 1
}

status() {
    _count=$(loaded_count)
    _dev=$(devtmpfs_ok)
    _st=off
    if [ -f "$MODDIR/disable" ]; then
        _st=disabled
    elif [ "$_count" -eq "$TOTAL" ] && [ "$_dev" = "1" ]; then
        _st=ok
    elif [ "$_count" -gt 0 ]; then
        _st=partial
    fi

    kv version "$(grep -m1 '^version=' "$MODDIR/module.prop" 2>/dev/null | cut -d= -f2)"
    kv kernel "$(uname -r 2>/dev/null)"
    kv device "$(getprop ro.product.device 2>/dev/null) $(getprop ro.product.model 2>/dev/null)"
    kv android "$(getprop ro.build.version.release 2>/dev/null)"
    kv status "$_st"
    kv loaded "$(loaded_list)"
    kv loaded_count "$_count"
    kv total "$TOTAL"
    kv devtmpfs "$_dev"
    kv target_kernel "$(target_kernel)"
    kv target_device "$(target_device)"
    kv autoload "$(toml_get autoload 0)"
    kv userns_any "$(toml_get userns_any 1)"
    kv devtmpfs_probe "$(toml_get devtmpfs_probe 2)"
    kv devtmpfs_hook "$(toml_get devtmpfs_hook 0)"
    kv allow_any_kernel "$(toml_get allow_any_kernel 0)"
    kv allow_any_device "$(toml_get allow_any_device 0)"
    kv droidspaces "$([ -n "$(find_dsp)" ] && printf 1 || printf 0)"
    if [ -f "$LOG" ]; then kv log_size "$(wc -c < "$LOG" 2>/dev/null | tr -d ' ')"; else kv log_size 0; fi
    kv updated "$(date '+%Y-%m-%d %H:%M:%S' 2>/dev/null)"
}

do_load() {
    if [ ! -r "$MODDIR/loader.sh" ]; then
        kv error "loader.sh missing"
        return 1
    fi
    # Execute through /system/bin/sh. Directly exec'ing a script from
    # /data/adb/modules can be denied by SELinux / noexec, which would
    # leave the modules unloaded without any kernel-side error.
    "$SH" "$MODDIR/loader.sh" webui >>"$LOG" 2>&1
    _rc=$?
    [ "$_rc" -ne 0 ] && kv error "loader rc=$_rc"
    status
}

do_set() {
    _key="$1"
    _val="$2"
    case "$_key" in
        AUTOLOAD)       _k=autoload;       _kind=bool ;;
        USERNS_ANY)     _k=userns_any;     _kind=bool ;;
        DEVTPFS_HOOK)   _k=devtmpfs_hook;  _kind=bool ;;
        DEVTPFS_PROBE)  _k=devtmpfs_probe; _kind=int ;;
        *)
            kv error "unknown key"
            return 2
            ;;
    esac

    if [ "$_kind" = "bool" ]; then
        case "$_val" in 0|1) ;; *) kv error "bad value"; return 2 ;; esac
        _tv=$(toml_bool "$_val")
    else
        case "$_val" in 0|1|2) ;; *) kv error "bad value"; return 2 ;; esac
        _tv="$_val"
    fi

    if ! toml_set "$_k" "$_tv"; then
        kv error "write failed"
        return 1
    fi
    chmod 600 "$CONFIG_FILE" 2>/dev/null

    kv ok 1
    kv key "$_key"
    kv value "$_val"
}

do_log() {
    _n="${1:-240}"
    case "$_n" in ''|*[!0-9]*) _n=240 ;; esac
    [ "$_n" -gt 500 ] && _n=500
    tail -n "$_n" "$LOG" 2>/dev/null || true
}

do_check() {
    _dsp=$(find_dsp)
    if [ -z "$_dsp" ]; then
        kv error "droidspaces binary not found"
        return 1
    fi
    if command -v timeout >/dev/null 2>&1; then
        timeout 45 "$_dsp" check 2>&1
    else
        "$_dsp" check 2>&1
    fi
}

do_diag() {
    "$SH" "$MODDIR/verify.sh" >/dev/null 2>&1
    _src=$CONFIG_DIR/droidspaces_lkm.verify.txt
    _dir=/sdcard/Download/DSH-Go/DroidSpaces-PYB110
    _dst="$_dir/droidspaces-diagnostic.txt"
    mkdir -p "$_dir" 2>/dev/null
    if cp -f "$_src" "$_dst" 2>/dev/null; then
        kv path "$_dst"
    else
        kv path "$_src"
    fi
    printf '%s\n' '---'
    tail -n 300 "$_src" 2>/dev/null
}

cmd="${1:-status}"
shift 2>/dev/null

case "$cmd" in
    status) status ;;
    load)   do_load ;;
    set)    do_set "${1:-}" "${2:-}" ;;
    log)    do_log "${1:-240}" ;;
    check)  do_check ;;
    diag)   do_diag ;;
    *)      kv error "unknown command" ;;
esac
