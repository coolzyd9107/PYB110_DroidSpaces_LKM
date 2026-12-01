#!/system/bin/sh
# KernelSU/BakaSU late-load stage (used by late-load root implementations).
MODDIR=${0%/*}
[ "$MODDIR" = "$0" ] && MODDIR=.
exec /system/bin/sh "$MODDIR/loader.sh" late-load
