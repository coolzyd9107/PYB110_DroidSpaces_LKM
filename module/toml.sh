#!/system/bin/sh
# TOML config helper shared by loader.sh and webui-api.sh.
#
# The live config is deliberately outside the module directory:
#   /data/adb/droidspaces-lkm/config.toml
# so KernelSU module updates do not overwrite user settings.
#
# Only the flat subset used by this module is supported:
#   key = true|false|0|1|2

CONFIG_DIR=${CONFIG_DIR:-/data/adb/droidspaces-lkm}
CONFIG_FILE=$CONFIG_DIR/config.toml
DEFAULT_CONFIG=${DEFAULT_CONFIG:-${MODDIR:-.}/config.example.toml}

toml_set() {
    _k="$1"
    _v="$2"
    _tmp="$CONFIG_FILE.tmp.$$"
    awk -v k="$_k" -v v="$_v" '
        BEGIN { done = 0 }
        $0 ~ "^[[:space:]]*" k "[[:space:]]*=" { print k " = " v; done = 1; next }
        { print }
        END { if (!done) print k " = " v }
    ' "$CONFIG_FILE" > "$_tmp" 2>/dev/null || { rm -f "$_tmp"; return 1; }
    mv -f "$_tmp" "$CONFIG_FILE" 2>/dev/null || { rm -f "$_tmp"; return 1; }
    return 0
}

_legacy_value() {
    _lk="$1"
    _lf="$2"
    sed -n "s/^[[:space:]]*${_lk}[[:space:]]*=//p" "$_lf" 2>/dev/null \
        | tail -n 1 | tr -d '\r' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'
}

_migrate_legacy() {
    _lf="$1"
    [ -r "$_lf" ] || return 0
    _v=$(_legacy_value AUTOLOAD "$_lf")
    case "$_v" in 0) toml_set autoload false ;; 1) toml_set autoload true ;; esac
    _v=$(_legacy_value USERNS_ANY "$_lf")
    case "$_v" in 0) toml_set userns_any false ;; 1) toml_set userns_any true ;; esac
    _v=$(_legacy_value DEVTPFS_PROBE "$_lf")
    case "$_v" in 0|1|2) toml_set devtmpfs_probe "$_v" ;; esac
    _v=$(_legacy_value DEVTPFS_HOOK "$_lf")
    case "$_v" in 0) toml_set devtmpfs_hook false ;; 1) toml_set devtmpfs_hook true ;; esac
    _v=$(_legacy_value ALLOW_ANY_KERNEL "$_lf")
    case "$_v" in 0) toml_set allow_any_kernel false ;; 1) toml_set allow_any_kernel true ;; esac
    _v=$(_legacy_value ALLOW_ANY_DEVICE "$_lf")
    case "$_v" in 0) toml_set allow_any_device false ;; 1) toml_set allow_any_device true ;; esac
}

toml_ensure() {
    mkdir -p "$CONFIG_DIR" 2>/dev/null
    if [ -f "$CONFIG_FILE" ]; then
        return 0
    fi
    if [ -f "$DEFAULT_CONFIG" ]; then
        cp -f "$DEFAULT_CONFIG" "$CONFIG_FILE" 2>/dev/null
    else
        cat > "$CONFIG_FILE" <<'DEFAULTS'
autoload = false
userns_any = true
devtmpfs_probe = 2
devtmpfs_hook = false
allow_any_kernel = false
allow_any_device = false
DEFAULTS
    fi
    chmod 600 "$CONFIG_FILE" 2>/dev/null

    # One-time migration from the old module-local key=value config.
    # Check both the current module path and the legacy module path, so an
    # in-place update from v1.2.x keeps the user's previous toggles.
    if [ -r "${MODDIR:-.}/config" ]; then
        _migrate_legacy "${MODDIR:-.}/config"
    elif [ -r /data/adb/modules/droidspaces_lkm/config ]; then
        _migrate_legacy /data/adb/modules/droidspaces_lkm/config
    fi
}

toml_raw() {
    _rk="$1"
    _rd="$2"
    _rv=""
    if [ -f "$CONFIG_FILE" ]; then
        _rv=$(sed -n "s/^[[:space:]]*${_rk}[[:space:]]*=[[:space:]]*//p" "$CONFIG_FILE" 2>/dev/null \
            | tail -n 1 | sed 's/[[:space:]]*#.*$//;s/^[[:space:]]*//;s/[[:space:]]*$//')
    fi
    case "$_rv" in
        \"*\") _rv=${_rv#\"}; _rv=${_rv%\"} ;;
        \'*\') _rv=${_rv#\'}; _rv=${_rv%\'} ;;
    esac
    if [ -n "$_rv" ]; then
        printf '%s' "$_rv"
    else
        printf '%s' "$_rd"
    fi
}

toml_get() {
    _gv=$(toml_raw "$1" "$2")
    case "$_gv" in
        true|TRUE|1) printf '1' ;;
        false|FALSE|0) printf '0' ;;
        *) printf '%s' "$_gv" ;;
    esac
}

toml_bool() {
    case "$1" in 1|true|TRUE) printf 'true' ;; *) printf 'false' ;; esac
}
