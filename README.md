<p align="center">
  <img src="docs/screenshots/07-final-app.png" alt="Luna KTV macOS application" width="280">
</p>

<h1 align="center">Luna KTV</h1>
<p align="center">One-click Maidong KTV launcher for macOS · Android TV · iPhone remote control</p>
<p align="center"><a href="README.zh-CN.md">简体中文</a> · <a href="docs/installation.md">Installation</a> · <a href="docs/troubleshooting.md">Troubleshooting</a> · <a href="docs/macos-app-setup.md">macOS App setup</a></p>

An independent, unofficial launcher for [Maidong KTV](https://github.com/ktv668899/maidong-ktv). Run the separately installed Android app on a Mac and control song selection from a phone on the same trusted local network.

## Features

- Start the Android TV emulator and Maidong KTV automatically.
- Detect Android boot and web-service readiness.
- Forward the remote-control service with ADB and socat.
- Open the Mac song-selection page and generate an optional phone QR code.
- Stop forwarding with Ctrl+C; clean up an emulator started by the launcher.

## 1. Create an Android TV emulator

Install [Android Studio](https://developer.android.com/studio). In Device Manager, create an AVD named `Luna_KTV` using the following configuration from the original tested setup:

| Setting | Value |
| --- | --- |
| Mac | Apple Silicon |
| Device | Television (1080p) |
| Android | Android 14 / API 34 |
| Services | Google APIs |
| System image | Android TV ARM 64 v8a |

<img src="docs/screenshots/01-emulator-setup.png" alt="Android TV emulator configuration" width="760">

## 2. Install Maidong KTV

Obtain the APK separately from the [upstream Releases page](https://github.com/ktv668899/maidong-ktv/releases). Verify its provenance before installing; do not blindly override security warnings. Start the emulator, install the APK, open the app and complete its initial catalog setup.

<img src="docs/screenshots/02-library-initialization.png" alt="First-run catalog initialization" width="760">

Test audio and video in the emulator before proceeding.

### No audio?

In the original setup, explicitly setting `hw.audioOutput = yes` in the AVD configuration and performing a Cold Boot restored audio. The precise cause was not isolated. See the [audio troubleshooting instructions](docs/troubleshooting.md#video-plays-but-audio-is-silent).

### Bluetooth microphone connected, but music still plays through the Mac?

If ordinary Mac audio plays through the Bluetooth karaoke microphone but the emulator does not, stop the emulator, set `hw.audioInput = no` and keep `hw.audioOutput = yes` in the AVD configuration. Select the Bluetooth device under macOS Sound > Output, then restart Luna KTV. This fixed the issue in the original personal setup; the exact audio-routing mechanism was not verified. No launcher or Automator changes are required. See [Bluetooth audio troubleshooting](docs/troubleshooting.md#bluetooth-microphone-connected-but-music-plays-through-mac-speakers).

## 3. Enable phone remote control

Install the required Homebrew dependency and optional QR tool:

```sh
brew install socat qrencode
```

The emulator's internal IP cannot normally be reached from an iPhone. The launcher bridges its HTTP service to the Mac's private LAN address. Both ports must remain **8765**: in the original setup, using 8766 externally produced HTTP 403 BAD_ORIGIN.

<img src="docs/screenshots/03-origin-debug-redacted.png" alt="HTTP 403 debugging in browser developer tools, redacted" width="640">

Connect the Mac and phone to the same trusted LAN. Use the launcher-generated QR code rather than the emulator's original QR code. Do not forward this service to the internet.

## 4. One-click startup

Download or clone this repository, then run from its root:

```sh
chmod +x scripts/Start_KTV.command
./scripts/Start_KTV.command
```

If your AVD has a different name:

```sh
KTV_AVD=Your_AVD ./scripts/Start_KTV.command
```

The launcher prints the Mac and phone URLs, optionally displays a QR code and opens the browser. Keep Terminal open. Press Ctrl+C when finished.

<img src="docs/screenshots/04-launcher-success-redacted.png" alt="Successful launcher output from the original prototype, redacted" width="680">

<img src="docs/screenshots/05-qr-and-browser-script.png" alt="Original prototype QR and browser automation implementation" width="680">

These screenshots document the original personal prototype, not a new execution of the revised public script. For configuration overrides and troubleshooting, see [installation](docs/installation.md) and [troubleshooting](docs/troubleshooting.md).

## 5. Turn the launcher into a Mac app

Use Automator to wrap the launcher in an Application with Run AppleScript. Save it in Applications, set a custom icon and optionally add it to the Dock. See the [complete macOS App setup guide](docs/macos-app-setup.md), including moving the script into Application Support.

<img src="docs/screenshots/06-automator-app-save.png" alt="Saving Luna KTV as an Automator application" width="680">

## 6. Customize the app icon

1. Prepare a square PNG image with a transparent background.
2. Open the PNG in Preview, press **Command+A**, then **Command+C**.
3. In Finder, open Applications and select **Luna KTV.app**.
4. Press **Command+I** to open Get Info.
5. Click the small application icon at the top-left of the Get Info window (not the large preview).
6. Press **Command+V** to replace the icon.
7. Close Get Info and optionally drag the app to the Dock. If the old icon is cached in the Dock, remove and re-add its shortcut.

To restore the default icon, select the small icon in Get Info and press Delete.

<img src="docs/screenshots/07-final-app.png" alt="Final Luna KTV application with customized icon" width="260">

The screenshot shows the finished app, not a standalone transparent icon asset. You can use your own artwork.

## Status and compatibility

The original personal setup was tested with Apple Silicon, Android 14, audio/video playback, Bluetooth karaoke microphone output, Mac browser control and iPhone remote control. The revised public launcher adds configurable paths, timeouts, device selection and cleanup; it still requires end-to-end macOS regression testing. Intel Macs, other Android versions and network configurations are unverified.

## Security, attribution and license

This project is not affiliated with the upstream authors. It distributes only launcher code and documentation, not the APK, songs, music videos or catalog. Obtain the APK from [Maidong KTV](https://github.com/ktv668899/maidong-ktv), review upstream terms and use only content you are entitled to access. The MIT license applies to this project's original launcher code and documentation only.

Use the remote-control service only on trusted private networks. Other devices on the LAN may be able to access it; LAN binding is not authentication. Never expose the port to the public internet.

Screenshots document the personal prototype and have been cropped or redacted where appropriate.
