# Aero OS Lite

Aero OS Lite is an independent Debian-based desktop distribution with an original dark-glass, neon-blue desktop. It is **not based on Ubuntu**.

## Current implementation

- Debian Trixie minimal base, x86-64.
- Custom Qt 6 Aero shell with a centered bottom dock and application launcher.
- Openbox window manager and LightDM login.
- BIOS + UEFI hybrid ISO target.
- Debian live installer entry and a terminal-based installer path.
- Btrfs and EXT4 filesystem tools.
- Manual update policy; unattended upgrades are not enabled.
- Btrfs snapshot/recovery utilities and documentation.
- Qt/C++ and Rust development tools.
- QEMU boot smoke test, ISO checksum, workflow artifact and GitHub Release.

## Build an ISO

1. Open **Actions → Build Aero OS Lite**.
2. Choose **Run workflow**.
3. Wait for the ISO build, ISO checks and QEMU smoke test.
4. Download the ISO and `SHA256SUMS` from the workflow artifact or GitHub prerelease.

A local build requires Debian Trixie with `live-build`, `debootstrap`, `squashfs-tools`, `xorriso`, `grub-pc-bin`, `grub-efi-amd64-bin`, and `dosfstools`.

```bash
sudo apt update
sudo apt install live-build debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin dosfstools
lb config
sudo lb build
```

## Hardware target

- Minimum target: 2 GB RAM (the full application suite may perform better with more).
- x86-64 processor.
- 20 GB free disk space recommended for installation.
- UEFI or legacy BIOS boot.

## Recovery

On an installed Btrfs system, create and list snapshots using the installed Btrfs tools or Timeshift. The installer should be used carefully: verify the target disk and back up important data before making partition changes.

## Release files

Each successful workflow run publishes:
- `Aero-OS-Lite-amd64.iso`
- `SHA256SUMS`
- `build-info.txt`

The release is marked as a prerelease until physical-hardware testing is complete.

## Validation status

This repository contains the initial implementation foundation. A successful ISO build and QEMU smoke test are required before calling a release boot-tested. The QEMU check verifies that the emulator can keep the ISO boot process running; it does **not** prove successful graphical login or installer correctness. Physical-hardware compatibility, disk installation, suspend/resume, graphics acceleration and application integration still require broader testing. Never install to a disk containing important data without a verified backup.


## Build status

The main-branch workflow runs the ISO build, BIOS/UEFI QEMU smoke tests, checksum generation and prerelease publication. Check the latest run under the repository's Actions tab; a release is created only if every required build and smoke-test step succeeds.
