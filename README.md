# FloatNotes

Sticky notes for macOS that stay on top of every window.

All your notes live in one window with a list and an editor, like the Notes app. Any note can also float as a small card above your other apps, including full screen ones, and follow you across desktop Spaces. Use a floating card for things you want to keep in view while you work: a command, a port number, a to-do.

## What it does

- A notes list window with search and a full size editor
- Any note can float above all other windows, or stay in the list only
- Drag a floating note by its colored strip
- Resize from any edge or corner
- Notes save as you type
- Position, size and color come back after a restart
- Six colors
- A menu bar icon for quick access

## Install

You need macOS 13 or later and the Xcode command line tools (`xcode-select --install`).

```bash
git clone https://github.com/gangmeipeter/FloatNotes.git
cd FloatNotes
./build.sh
cp -R FloatNotes.app /Applications/
open /Applications/FloatNotes.app
```

The build takes about a minute. There are no dependencies.

To start it at login, open System Settings, go to General, then Login Items, and add FloatNotes.

## Use

- The notes list opens when you start the app. Click the Dock icon or press Cmd+0 to bring it back.
- Press Cmd+N for a new note in the list, or Cmd+Shift+N for a new floating note.
- In the list window, the pin button makes the selected note float or stop floating.
- Click the `...` on a floating note to change its color, stop it floating, find it in the list or delete it.
- The menu bar icon can open the list, add a floating note, and show or hide all floating notes.

## Where notes are stored

Notes are plain JSON on your Mac:

```
~/Library/Application Support/FloatNotes/notes.json
```

Nothing is sent anywhere. There is no sync.

## Code

The whole app is one file, [Sources/main.swift](Sources/main.swift), written in Swift with AppKit and SwiftUI. Each floating note is an `NSPanel` at the floating window level.

## License

MIT. See [LICENSE](LICENSE).
