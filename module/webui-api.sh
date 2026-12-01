#!/system/bin/sh
# WebUI backend for the PYB110 Droidspaces LKM module.
# Every command is a fixed verb; the only values accepted from JS are the
# allowlisted config keys and their enumerated values.

MODDIR=${0%/*}
[ "$MODDIR" = "$0" ] && MODDIR=.
SH=/system/bin/sh
[ -x "$SH" ] || SH=sh
CONFIG="$MODDIR/config"
LOG=/data/adb/droidspaces_lkm.log
STATUS_FILE=/data/adb/droidspaces_lkm.status
TOTAL=4
MODULES="droid_lkm macvlan ip6table_nat droid_lkm_misc"

cfg_get() {
    _key="$1"
    _def="$2"
    _val=""
    if [ -r "$CONFIG" ]; then
        _val=$(grep -E "^[[:space:]]*${_key}=" "$CONFIG" 2>/dev/null \
            | tail -n 1 | cut -d= -f2- | tr -d '\r' \
            | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    fi
    if [ -n "$_val" ]; then printf '%s' "$_val"; else printf '%s' "$_def"; fi
}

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
    grep -q '^devtmpfs$' /proc/filesystems 2>/dev/null && printf 1 || printf 0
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
    kv autoload "$(cfg_get AUTOLOAD 0)"
    kv userns_any "$(cfg_get USERNS_ANY 1)"
    kv devtmpfs_probe "$(cfg_get DEVTPFS_PROBE 0)"
    kv devtmpfs_hook "$(cfg_get DEVTPFS_HOOK 0)"
    kv allow_any_kernel "$(cfg_get ALLOW_ANY_KERNEL 0)"
    kv allow_any_device "$(cfg_get ALLOW_ANY_DEVICE 0)"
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
        AUTOLOAD|USERNS_ANY|DEVTPFS_HOOK)
            case "$_val" in 0|1) ;; *) kv error "bad value"; return 2 ;; esac
            ;;
        DEVTPFS_PROBE)
            case "$_val" in 0|1|2) ;; *) kv error "bad value"; return 2 ;; esac
            ;;
        *)
            kv error "unknown key"
            return 2
            ;;
    esac

    touch "$CONFIG" 2>/dev/null
    _tmp="$CONFIG.tmp.$$"
    awk -v k="$_key" -v v="$_val" '
        BEGIN { done = 0 }
        $0 ~ "^[[:space:]]*" k "=" { print k "=" v; done = 1; next }
        { print }
        END { if (!done) print k "=" v }
    ' "$CONFIG" > "$_tmp" 2>/dev/null || { rm -f "$_tmp"; kv error "write failed"; return 1; }
    mv -f "$_tmp" "$CONFIG" 2>/dev/null || { rm -f "$_tmp"; kv error "replace failed"; return 1; }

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
    _src=/data/adb/droidspaces_lkm.verify.txt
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
