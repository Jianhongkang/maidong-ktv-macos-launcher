# Luna KTV — Maidong KTV macOS Launcher

Unofficial macOS launcher for [Maidong KTV](https://github.com/ktv668899/maidong-ktv). It starts an Android TV emulator, launches the separately installed Android application, forwards its local remote-control service, opens the browser and displays an optional phone QR code.

[简体中文](README.zh-CN.md) · [Installation](docs/installation.md) · [Troubleshooting](docs/troubleshooting.md) · [macOS App setup](docs/macos-app-setup.md)

## Requirements

- Apple Silicon Mac; Android Studio and an ARM64 Android TV AVD. The original personal setup was tested with Android 14 (API 34).
- Maidong KTV APK installed separately from its upstream release; complete initial library setup.
- Homebrew dependencies: `brew install socat qrencode` (QR support is optional).

## Quick start

```sh
chmod +x scripts/Start_KTV.command
./scripts/Start_KTV.command
```

Default AVD name: `Luna_KTV`. Override it with `KTV_AVD=Your_AVD ./scripts/Start_KTV.command`. The launcher displays the Mac and phone URLs. The phone must be on a trusted local network; keep the Terminal window open. Press Ctrl+C to stop the launcher and its forwarding service; an emulator started by the launcher is stopped as well.

The public launcher is a revised version of a personally tested setup; it has not yet been end-to-end tested on other Macs. Intel Macs and other Android versions are unverified.

## Scope and attribution

This independent project contains launcher scripts and documentation only. The Android app, songs, music videos and catalog are not included. Maidong KTV belongs to its upstream authors and is subject to its own terms and third-party rights. Obtain the APK from upstream, review its terms and use only content you are entitled to access. The MIT license here applies only to original launcher code and documentation. Do not expose the remote-control port to the public internet or untrusted networks.
