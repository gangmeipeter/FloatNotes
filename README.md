# FloatNotes

Sticky notes for macOS that stay on top of every window.

Each note is a small card. It floats above your other apps, including full screen ones, and follows you across desktop Spaces. Use it for things you want to keep in view while you work: a command, a port number, a to-do.

## What it does

- Notes stay above all other windows
- Drag a note by its colored strip
- Resize from any edge or corner
- Notes save as you type
- Position, size and color come back after a restart
- Six colors
- Lives in the menu bar, with no Dock icon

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

- Click the note icon in the menu bar for New Note, Show / Hide All and Quit.
- Click the `...` on a note to change its color, add another note or delete it.
- Click the title or the text to edit.

## Where notes are stored

Notes are plain JSON on your Mac:

```
~/Library/Application Support/FloatNotes/notes.json
```

Nothing is sent anywhere. There is no sync.

## Code

The whole app is one file, [Sources/main.swift](Sources/main.swift), written in Swift with AppKit and SwiftUI. Each note is an `NSPanel` at the floating window level.

## License

MIT. See [LICENSE](LICENSE).
