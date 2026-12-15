# Aero OS Lite

**Aero OS Lite** is a Debian Trixie-based x86-64 desktop distribution. It is not Ubuntu. The project ships an original Qt 6/C++ Aero shell with a dark-glass interface, neon-blue accents and a centered bottom dock.

## Implemented system

- **Base:** Debian Trixie minimal, systemd, live-boot and NetworkManager.
- **Desktop:** Qt 6 Aero shell, Openbox window manager, LightDM session, centered bottom dock, Start menu, full-screen application launcher and live clock.
- **Visual design:** dark GTK defaults, Inter font, generated Aero wallpaper, picom glass/blur compositor, rounded-window shadows and fading.
- **Performance:** Aero Effects profiles: low, balanced, high and off, so effects can be reduced or disabled on slower graphics.
- **Tray and hardware controls:** NetworkManager, Wi-Fi/VPN controls, Bluetooth applet, volume applet, power manager, notifications and clipboard manager.
- **Applications:** Firefox ESR, Thunar, Mousepad, LibreOffice, VLC, GIMP, Evince, Ristretto, archive manager, terminal, system monitor and settings.
- **Installers:** Calamares graphical installer plus Debian Installer media support (graphical and text boot entries).
- **Filesystems:** EXT4 and Btrfs tools; Calamares partitioning can select the target filesystem. Timeshift supports rsync and Btrfs snapshot modes.
- **Recovery:** Timeshift GUI, snapshot creation and snapshot listing. Configure a snapshot destination after installing Aero OS Lite.
- **Updates:** manual APT update/upgrade launcher; automatic unattended upgrades are not enabled.
- **Development:** C/C++ toolchain, Qt 6 development files, CMake, Ninja, Clang, GDB, Rust and Cargo.

## Build and release

Open **Actions → Build Aero OS Lite → Run workflow**. A successful run:

1. Validates shell scripts, source synchronization and required components.
2. Checks every requested package against Debian Trixie package metadata.
3. Builds the hybrid ISO inside a Debian Trixie container using live-build.
4. Checks the ISO boot catalog for BIOS and UEFI boot entries.
5. Runs QEMU smoke tests for both firmware paths with a 2 GB guest.
6. Generates SHA256 checksums and build metadata.
7. Uploads the ISO artifact and publishes a GitHub prerelease.

Release files:
- Aero-OS-Lite-amd64.iso
- SHA256SUMS
- build-info.txt

## Hardware target

- Minimum target: 2 GB RAM (the full application suite is more comfortable with additional memory).
- x86-64 CPU.
- UEFI or legacy BIOS.
- 20 GB free installation space recommended.

## Local build

Use Debian Trixie and install live-build, debootstrap, squashfs-tools, xorriso, grub-pc-bin, grub-efi-amd64-bin, syslinux, isolinux, dosfstools and mtools. Then run the same configuration and build commands shown in the GitHub Actions workflow.

## Validation limits

The QEMU job is a boot-process smoke test for BIOS and UEFI, not a full visual acceptance test. It does not prove that every GPU, Wi-Fi chipset, suspend/resume path, physical installer or recovery scenario works. The first successful ISO must still be tested interactively in QEMU and on real hardware before calling the distribution production-ready. Back up important data before installing or restoring snapshots.
