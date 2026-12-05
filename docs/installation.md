# Installation / 安装

1. Install Android Studio on Apple Silicon macOS. In Device Manager choose Television (1080p), Android 14 / API 34, Google APIs, Android TV ARM64 v8a system image (if available). Name the AVD Luna_KTV or configure KTV_AVD.
2. Start the emulator. Download the APK separately from the upstream project's release page and verify its provenance. Install it by dragging the APK into the emulator or using adb install with its actual path. Open the app and complete initial setup. Test audio and video before using the launcher. Do not blindly override security warnings or disable Play Protect.
3. Install Homebrew from its official site if needed, then run brew install socat qrencode. qrencode is optional.
4. Clone or download this repository; from its root run chmod +x scripts/Start_KTV.command and then ./scripts/Start_KTV.command.
5. The script prints the Mac URL and phone URL. Connect both devices to the same trusted LAN. Keep the terminal open and press Ctrl+C when finished.

## Configuration

- ANDROID_SDK_ROOT (or ANDROID_HOME): SDK location; default ~/Library/Android/sdk.
- KTV_AVD: emulator name; default Luna_KTV.
- KTV_INTERFACE: optional LAN interface override, e.g. en0. VPN/default route changes may require it.
- KTV_BOOT_TIMEOUT: Android boot timeout in seconds, default 180.
- The HTTP port is deliberately fixed at 8765 for upstream origin validation.

首次运行请先手动确认模拟器中能够播放歌曲。该脚本不会下载 APK 或绕过安装权限，也不会自动安装 Homebrew。仅在可信家庭网络使用。
