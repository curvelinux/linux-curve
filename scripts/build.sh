#!/bin/sh
# SPDX-License-Identifier: 0BSD
# Build bzImage and loadable modules with Clang/LLD (LLVM=1 LLVM_IAS=1).
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
LINUX_DIR="${1:-$REPO_DIR/linux}"
JOBS="${JOBS:-8}"

if [ ! -f "$LINUX_DIR/Makefile" ]; then
	echo "error: invalid Linux source tree: $LINUX_DIR" >&2
	exit 1
fi

export LC_ALL=C.UTF-8
export TZ=UTC
export KBUILD_BUILD_TIMESTAMP='Thu Jan  1 00:00:00 UTC 1970'
export KBUILD_BUILD_USER=curve
export KBUILD_BUILD_HOST=curve

cp "$REPO_DIR/config/config.x86_64" "$LINUX_DIR/.config"
make -C "$LINUX_DIR" LLVM=1 LLVM_IAS=1 olddefconfig
make -C "$LINUX_DIR" -j"$JOBS" LLVM=1 LLVM_IAS=1 bzImage modules
echo "built $(make -s -C "$LINUX_DIR" LLVM=1 LLVM_IAS=1 kernelrelease)"
