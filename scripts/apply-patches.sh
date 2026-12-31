#!/bin/sh
# SPDX-License-Identifier: 0BSD
# Apply Curve Linux kernel patches onto linux/ or a target kernel tree.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
TARGET="${1:-$REPO_DIR/linux}"
PATCH_DIR="$REPO_DIR/patches"

if [ ! -d "$TARGET" ]; then
	echo "error: target kernel tree not found: $TARGET" >&2
	exit 1
fi

if [ ! -d "$PATCH_DIR" ]; then
	echo "error: patch directory not found: $PATCH_DIR" >&2
	exit 1
fi

found=0
for p in "$PATCH_DIR"/*.patch; do
	[ -f "$p" ] || continue
	found=1
	echo "applying $(basename -- "$p") -> $TARGET"
	patch -d "$TARGET" -p1 -N --fuzz=0 < "$p"
done

if [ "$found" -eq 0 ]; then
	echo "warning: no patches found in $PATCH_DIR" >&2
fi
