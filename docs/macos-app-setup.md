# macOS App setup / 封装成 App

After verifying the launcher in Terminal:

```sh
mkdir -p "$HOME/Library/Application Support/Luna KTV"
cp scripts/Start_KTV.command "$HOME/Library/Application Support/Luna KTV/"
chmod +x "$HOME/Library/Application Support/Luna KTV/Start_KTV.command"
```

Open Automator, select New Document > Application, and add Run AppleScript. Replace its content with:

```applescript
on run {input, parameters}
    set scriptPath to (POSIX path of (path to home folder)) & "Library/Application Support/Luna KTV/Start_KTV.command"
    tell application "Terminal"
        activate
        do script "exec /bin/bash " & quoted form of scriptPath
    end tell
    return input
end run
```

Save as Luna KTV in Applications. If macOS requests permission to control Terminal, review and approve it if expected. Test the app before removing the old desktop launcher. Drag it to Dock if desired. Keep the Terminal window open; Ctrl+C stops the launcher and associated forwarding. An emulator launched by the script is stopped during cleanup.

## Customize the app icon / 更换专属图标

1. Prepare a square transparent PNG.
2. Open it in Preview (预览), then press Command+A and Command+C.
3. In Finder > Applications (应用程序), select Luna KTV.app and press Command+I to open Get Info (显示简介).
4. Select the small icon at the top left, then press Command+V.
5. Close Get Info. If the Dock retains the old icon, remove and re-add its shortcut.

To restore the default, select the small icon in Get Info and press Delete. Use only artwork you have permission to use.

<img src="screenshots/07-final-app.png" alt="Final customized Luna KTV icon" width="260">
