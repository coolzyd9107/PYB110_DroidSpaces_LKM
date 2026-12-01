#!/system/bin/sh
# KernelSU late_start service stage.
MODDIR=${0%/*}
[ "$MODDIR" = "$0" ] && MODDIR=.
exec /system/bin/sh "$MODDIR/loader.sh" service
