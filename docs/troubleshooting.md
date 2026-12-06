# Troubleshooting / 常见问题

## Video plays but audio is silent

Check Mac sound output and emulator media volume. Stop the emulator. Find the AVD config under ~/.android/avd (the actual name may differ). For the default AVD:

```sh
CFG="$HOME/.android/avd/Luna_KTV.avd/config.ini"
cp "$CFG" "$CFG.bak"
sed -i '' '/^hw.audioOutput[[:space:]]*=/d' "$CFG"
printf '%s\n' 'hw.audioOutput = yes' >> "$CFG"
```

Use Device Manager > Cold Boot, not Wipe Data. This combination restored audio in the personal setup; the precise cause was not isolated.

## Bluetooth microphone connected but music plays through Mac speakers

If normal macOS audio (for example, a browser video) plays through a Bluetooth karaoke microphone with a built-in speaker, but Maidong KTV still uses the Mac speakers, try disabling the emulator's audio input while keeping audio output enabled.

如果 Mac 普通音乐能通过蓝牙话筒播放，但 KTV 仍从电脑外放，可以尝试关闭模拟器音频输入，保留音频输出。

1. Stop Luna KTV and make sure the emulator has shut down.
2. Back up the AVD configuration and update the two settings. Substitute your actual AVD name if necessary.

```sh
CFG="$HOME/.android/avd/Luna_KTV.avd/config.ini"
cp -p "$CFG" "$CFG.audio.bak"
sed -i '' '/^hw.audioInput[[:space:]]*=/d; /^hw.audioOutput[[:space:]]*=/d' "$CFG"
printf '%s\n' 'hw.audioInput = no' 'hw.audioOutput = yes' >> "$CFG"
grep -i audio "$CFG"
```

3. Connect the Bluetooth microphone and select it in macOS System Settings > Sound > Output.
4. Restart Luna KTV (Cold Boot if necessary) and test playback. Do not select Wipe Data.

This fixed Bluetooth playback in the personal Apple Silicon / Android 14 prototype. An input/output routing or Bluetooth profile conflict is a possible explanation, not a confirmed root cause. Disabling emulator audio input prevents Android apps from recording through that input; it does not disable a microphone's independent hardware mixing if supported. A Bluetooth microphone without speaker playback or hardware mixing may behave differently.

The AVD setting persists across launches. No changes to the shell launcher or Automator app are needed. To restore the original audio input setting, stop the emulator and restore the backup:

```sh
cp -p "$CFG.audio.bak" "$CFG"
```

## Phone cannot open the QR link

The Android emulator uses an isolated network. Its internal address (often 10.0.2.15) is not the Mac's LAN address. Use the launcher-generated QR or the printed phone URL. Ensure the phone and Mac are on the same trusted Wi-Fi, with client isolation disabled if appropriate. Review macOS firewall settings; do not disable the firewall wholesale.

## 403 BAD_ORIGIN

The personal setup reproduced HTTP 403 when forwarding to port 8766; switching the external port to 8765 fixed it. Keep both ends at 8765 and do not disable origin validation.

Manual diagnosis (with the correct emulator selected):

```sh
ADB="$HOME/Library/Android/sdk/platform-tools/adb"
"$ADB" devices
"$ADB" forward tcp:8765 tcp:8765
curl -I http://localhost:8765/
IP=$(ipconfig getifaddr en0)
socat "TCP-LISTEN:8765,bind=$IP,reuseaddr,fork" TCP:127.0.0.1:8765
```

Run manual forwarding only when the launcher is stopped, and use the actual Wi-Fi interface. Open the root URL, not /mobile. Stop socat and remove the ADB forward after testing.

## Port in use / boot timeout

Stop the prior launcher or manual socat session. Inspect listeners with lsof -nP -iTCP:8765 -sTCP:LISTEN. Do not kill unrelated processes. Confirm the correct AVD and APK in Android Studio. The emulator log is in ${TMPDIR:-/tmp}/maidong-ktv-emulator.log.

## Known limitations

Only the original Apple Silicon / API 34 setup has been exercised end to end. This revised public launcher requires macOS regression testing. Multiple emulators, network changes during runtime, VPNs, alternative SDK installations and future upstream releases may need additional testing.
