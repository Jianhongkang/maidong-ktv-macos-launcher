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

For a custom icon, open your own PNG in Preview, select all and copy. In Finder select the app, open Get Info, select the small icon at top left, and paste. Do not include third-party artwork without permission.
