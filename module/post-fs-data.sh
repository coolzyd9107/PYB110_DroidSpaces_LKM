#!/system/bin/sh
# KernelSU post-fs-data stage. Loading is idempotent and guarded.
MODDIR=${0%/*}
[ "$MODDIR" = "$0" ] && MODDIR=.
exec /system/bin/sh "$MODDIR/loader.sh" post-fs-data
