# linux-curve

Curve Linux kernel configuration, KestrelFS integration patch, and build scripts targeting upstream Linux stable `v7.3.11` with `CONFIG_LOCALVERSION="-curve"`.

## Layout

- `linux/` — shallow git submodule pinned to upstream Linux `v7.3.11` (`5e357b17c0c27529e0b1b9f1cf9abac3050b4d6f`).
- `config/config.x86_64` — Curve Linux x86_64 kernel configuration built with Clang/LLD (`LLVM=1 LLVM_IAS=1`).
- `patches/0001-fs-add-kestrelfs.patch` — integrates KestrelFS v1.0.3 into `fs/kestrel/`.
- `scripts/` — POSIX shell helpers (`apply-patches.sh`, `regen-kestrelfs-patch.sh`, `update-config.sh`, `build.sh`, `export-recipe.sh`).

## Key Kernel Features

- Release string: `7.3.11-curve`
- Filesystems: built-in KestrelFS (`CONFIG_KESTREL_FS=y`), EROFS with xattr/ACL/security/zstd/lzma (`CONFIG_EROFS_FS=y`), OverlayFS (`CONFIG_OVERLAY_FS=y`), FUSE, loop devices
- Networking and virtualization: nftables (inet/ct/nat/masq), TUN/TAP, veth, bridge/br_netfilter, WireGuard, KVM (Intel/AMD), vhost_net
- Desktop and hardware: DRM/KMS, Bluetooth (btusb/vhci), uhid, i2c-dev (DDC/CI), rtw88_8821ce, zram with zstd default compression
- Android container support (Waydroid): `CONFIG_ANDROID_BINDER_IPC=y`, `CONFIG_ANDROID_BINDERFS=y`, `CONFIG_ANDROID_BINDER_DEVICES="binder,hwbinder,vndbinder"`, `CONFIG_MEMFD_CREATE=y`, `CONFIG_PSI=y`

## Usage

Clone with a shallow submodule checkout:

    git clone --recurse-submodules --shallow-submodules https://github.com/curvelinux/linux-curve.git

Apply patches and build:

    ./scripts/apply-patches.sh
    JOBS=8 ./scripts/build.sh

Sync updated config and patches into the `core/linux` packaging recipe:

    ./scripts/export-recipe.sh /path/to/gitlab/core/linux

## License

Curve Linux scripts and configuration in this repository are licensed under 0BSD. Kernel patches under `patches/` are licensed under GPL-2.0-only; see `LICENSE` for details.
