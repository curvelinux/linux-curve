#!/bin/sh
# SPDX-License-Identifier: 0BSD
# Regenerate patches/0001-fs-add-kestrelfs.patch from a KestrelFS checkout
# against the pinned upstream Linux tree in linux/.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
KFS_DIR="${1:-/home/lesserfield/Projects/filesystem/kestrelfs}"
LINUX_DIR="${2:-$REPO_DIR/linux}"
OUT_PATCH="$REPO_DIR/patches/0001-fs-add-kestrelfs.patch"

if [ ! -d "$KFS_DIR/kernel" ] || [ ! -f "$KFS_DIR/include/kfs_format.h" ]; then
	echo "error: invalid KestrelFS checkout: $KFS_DIR" >&2
	exit 1
fi
if [ ! -f "$LINUX_DIR/fs/Kconfig" ] || [ ! -f "$LINUX_DIR/fs/Makefile" ]; then
	echo "error: invalid Linux source tree: $LINUX_DIR" >&2
	exit 1
fi

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT INT TERM

mkdir -p "$TMPDIR/a/fs" "$TMPDIR/b/fs/kestrel"
cp "$LINUX_DIR/fs/Kconfig" "$TMPDIR/a/fs/Kconfig"
cp "$LINUX_DIR/fs/Kconfig" "$TMPDIR/b/fs/Kconfig"
cp "$LINUX_DIR/fs/Makefile" "$TMPDIR/a/fs/Makefile"
cp "$LINUX_DIR/fs/Makefile" "$TMPDIR/b/fs/Makefile"

# Hook KestrelFS into fs/Kconfig right after EROFS (or ext4 if absent).
awk '
	/source "fs\/erofs\/Kconfig"/ {
		print
		print "source \"fs/kestrel/Kconfig\""
		inserted=1
		next
	}
	{ print }
	END {
		if (!inserted) exit 1
	}
' "$TMPDIR/a/fs/Kconfig" > "$TMPDIR/b/fs/Kconfig"

# Hook KestrelFS into fs/Makefile at the end of the filesystem entries.
printf 'obj-$(CONFIG_KESTREL_FS)\t+= kestrel/\n' >> "$TMPDIR/b/fs/Makefile"

cp "$KFS_DIR/kernel/Kconfig" "$TMPDIR/b/fs/kestrel/Kconfig"
cp "$KFS_DIR/kernel/"*.c "$KFS_DIR/kernel/"*.h "$TMPDIR/b/fs/kestrel/"
cp "$KFS_DIR/include/kfs_format.h" "$TMPDIR/b/fs/kestrel/kfs_format.h"

# Generate in-tree fs/kestrel/Makefile for built-in or module builds.
cat > "$TMPDIR/b/fs/kestrel/Makefile" <<'EOF'
# SPDX-License-Identifier: GPL-2.0-only
obj-$(CONFIG_KESTREL_FS) += kestrel.o

kestrel-y := super.o checkpoint.o recovery.o segment.o gc.o \
	     inode.o extent.o file.o dir.o xattr.o csum.o
EOF

mkdir -p "$(dirname -- "$OUT_PATCH")"
KVER=$(make -s -C "$LINUX_DIR" kernelversion 2>/dev/null || echo "unknown")
{
	printf 'From: Curve Linux <buhflipexplode@proton.me>\n'
	printf 'Subject: [PATCH] fs: add KestrelFS v1.0.3 for Linux %s\n\n' "$KVER"
	printf 'Integrate the native KestrelFS filesystem driver under fs/kestrel/.\n\n'
	printf -- '---\n'
	(cd "$TMPDIR" && LC_ALL=C diff -ruN a b || [ $? -eq 1 ])
} > "$OUT_PATCH"

echo "wrote $OUT_PATCH"
