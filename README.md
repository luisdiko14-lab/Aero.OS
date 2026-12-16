# Aero OS Super Lite

**Aero OS Super Lite** is the separate Alpine Linux edition of Aero OS. It lives on the `alpine-super-lite` branch. The original Debian-based Aero OS Lite remains on `main` and is not modified by Super Lite development.

## Super Lite design

- **Base:** Alpine Linux x86_64, musl libc, OpenRC and `apk`.
- **Desktop:** existing Aero Qt 6/C++ shell, Openbox, tint2 and optional picom compositor.
- **Lightweight approach:** no Debian live-build, APT, systemd, Calamares or large office/graphics suite.
- **Boot:** Alpine's official mkimage pipeline, hybrid ISO with BIOS and UEFI boot support.
- **Filesystems:** EXT4 and Btrfs tools, FAT utilities, partitioning and encryption utilities.
- **Networking:** NetworkManager, Wi-Fi and VPN packages, Bluetooth support.
- **Audio:** PipeWire, WirePlumber and ALSA utilities.
- **Development:** C/C++, Qt 6, CMake, Ninja, Rust and Cargo.
- **Updates:** manual Alpine package updates using `apk`; no unattended upgrades.
- **Live desktop:** automatic Aero live-session login on tty1.

## Build

Open **Actions → Build Aero OS Super Lite → Run workflow** on the `alpine-super-lite` branch. It installs Alpine build tools, validates Alpine packages, compiles the Aero Qt shell, builds an ISO through Alpine's official `mkimage.sh`, checks BIOS/UEFI entries, runs QEMU smoke tests and publishes the ISO with SHA256 metadata.

## Aero OS Ultra Lite

**Aero OS Ultra Lite** is built from source with Buildroot. Its target image contains a Buildroot-built Linux kernel, musl toolchain, BusyBox userspace, Xorg, Openbox and the Aero Qt shell; it does not use an Alpine or Debian root filesystem. Buildroot is only the cross-build system. The live root filesystem is a compressed initramfs inside a BIOS/UEFI ISO.

Open **Actions → Build Aero OS Ultra Lite → Run workflow** on the `alpine-super-lite` branch to build the ISO and run BIOS/UEFI QEMU smoke tests. The Aero launcher hides applications that are not installed in this minimal image.

## Interactive VM testing

Open **Actions → Test Aero OS Super Lite in QEMU VM → Run workflow**. Supply a direct ISO URL and choose RAM (2–12 GB), CPU (1–4 cores), runtime (1–300 minutes) and BIOS/UEFI. It starts QEMU with VNC, exposes noVNC through a Cloudflare Quick Tunnel and prints the browser URL in the Actions log.

## Package management

Alpine uses `apk`, not APT:

```sh
doas apk update
doas apk upgrade
doas apk add package-name
```

## Validation limits

The QEMU smoke test checks that the boot process remains alive; it does not prove graphical login, Wi-Fi, audio, installer or physical hardware compatibility. The first ISO must be tested interactively through VNC before calling the desktop production-ready.
