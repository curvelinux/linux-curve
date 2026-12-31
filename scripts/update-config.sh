#!/bin/sh
# SPDX-License-Identifier: 0BSD
# Migrate and normalize config/config.x86_64 against a Linux source tree
# using Clang/LLD (LLVM=1 LLVM_IAS=1 olddefconfig).
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
LINUX_DIR="${1:-$REPO_DIR/linux}"
CONFIG_FILE="$REPO_DIR/config/config.x86_64"

if [ ! -f "$LINUX_DIR/Makefile" ]; then
	echo "error: invalid Linux source tree: $LINUX_DIR" >&2
	exit 1
fi
if [ ! -f "$CONFIG_FILE" ]; then
	echo "error: config not found: $CONFIG_FILE" >&2
	exit 1
fi

cp "$CONFIG_FILE" "$LINUX_DIR/.config"
make -C "$LINUX_DIR" LLVM=1 LLVM_IAS=1 olddefconfig
cp "$LINUX_DIR/.config" "$CONFIG_FILE"
echo "updated $CONFIG_FILE (kernelrelease: $(make -s -C "$LINUX_DIR" LLVM=1 LLVM_IAS=1 kernelrelease))"
