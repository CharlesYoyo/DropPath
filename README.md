<p align="center"><img src="docs/icon.png" width="128" alt="DropPath icon"></p>
<h1 align="center">DropPath</h1>
<p align="center">Drag a file to the menu bar. Its path is on your clipboard.</p>
<p align="center"><a href="https://charlesyoyo.github.io/DropPath/">Website</a> · <b>English</b> · <a href="README.zh-CN.md">简体中文</a></p>

DropPath is a tiny native macOS menu bar app. Drag files or folders from Finder onto its icon and their absolute paths are copied, ready to paste into a terminal, an editor or a chat with an AI assistant.

- **Files, folders and multiple selections.** Several paths are separated by newlines.
- **Plain paths.** Spaces and non-ASCII characters are kept as they are, with no shell quoting added.
- **Floating drop zone.** While you drag a file towards the top of the screen, a panel appears just below the menu bar, so you can let go early instead of hitting the top edge and triggering Mission Control. It can be turned off from the menu.
- **Launch at login.** One menu toggle, kept in sync with System Settings.
- **Private by design.** No network access, no file contents read, no path history, no Accessibility permission, no Dock icon.
- **English and Simplified Chinese.** The interface follows your system language.

## Install

Requires macOS 13 or later, on Apple silicon or Intel.

1. Download `DropPath.zip` from the [latest release](https://github.com/CharlesYoyo/DropPath/releases/latest).
2. Unzip it and move `DropPath.app` to your Applications folder.
3. The first time you open it, macOS says it cannot verify the developer. DropPath is free and open source and has not paid for Apple's certification; nothing is wrong with the app. Allow it once:
   1. Double-click DropPath, then click **Done** in the warning.
   2. Open System Settings → Privacy & Security, scroll down and click **Open Anyway** next to DropPath.
   3. Confirm once more. From now on it opens normally.

<details>
<summary>Comfortable with Terminal? One command does the same</summary>

```sh
xattr -dr com.apple.quarantine /Applications/DropPath.app
```

</details>

## Use

1. Select files or folders in Finder.
2. Drag them towards the top of the screen and drop them on the floating drop zone, or directly on the menu bar icon.
3. A checkmark confirms the copy. Press ⌘V to paste.

Click the menu bar icon for the last copied item, the drop zone and launch-at-login toggles, help and Quit. If the menu bar is full, hold ⌘ and drag other icons to make room.

## Build from source

Requires Xcode Command Line Tools with Swift 5.9 or later.

```sh
bash scripts/build.sh
open dist/DropPath.app
```

The build is ad-hoc signed and targets your Mac's architecture. Options, set as environment variables:

| Variable | Effect |
|---|---|
| `UNIVERSAL=1` | Build for both Apple silicon and Intel (needs full Xcode) |
| `VERSION=1.2.3` | Stamp the app version |
| `ZIP=1` | Also write `dist/DropPath.zip` |

`swift scripts/make-icon.swift` regenerates `Resources/AppIcon.icns`.

## Test

```sh
bash scripts/test.sh
```

The tests use private pasteboards, so your clipboard is not touched. They cover Unicode, spaces, folders, multiple selections, rejection of web links and plain text, stale drag data, and drop zone placement across multiple displays. Real Finder drags and full-screen spaces need a manual check; the steps are in the [Chinese README](README.zh-CN.md#验证).

## How it works

The menu bar item and the floating panel are both ordinary AppKit drag destinations registered for file URLs. To know when to show the panel, DropPath polls the system drag pasteboard's change count and the mouse button state ten times a second. There is no event tap, which is why no Accessibility permission is needed.

## License

[MIT](LICENSE)
