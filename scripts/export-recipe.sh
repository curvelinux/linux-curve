#!/bin/sh
# SPDX-License-Identifier: 0BSD
# Export config.x86_64 and patches/0001-fs-add-kestrelfs.patch into the
# Curve core/linux packaging recipe directory.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
RECIPE_DIR="${1:-/home/lesserfield/lfs/gitlab/core/linux}"

if [ ! -d "$RECIPE_DIR" ]; then
	echo "error: recipe directory not found: $RECIPE_DIR" >&2
	exit 1
fi

cp "$REPO_DIR/config/config.x86_64" "$RECIPE_DIR/config.x86_64"
cp "$REPO_DIR/patches/0001-fs-add-kestrelfs.patch" "$RECIPE_DIR/0001-fs-add-kestrelfs.patch"
echo "exported config.x86_64 and 0001-fs-add-kestrelfs.patch -> $RECIPE_DIR"
sha256sum "$RECIPE_DIR/config.x86_64" "$RECIPE_DIR/0001-fs-add-kestrelfs.patch"
