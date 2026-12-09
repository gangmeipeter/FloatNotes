<img src="docs/icon.png" width="96" alt="FloatNotes icon">

# FloatNotes

Notes for macOS that can float on top of every window.

![The notes list window, with a list of notes on the left and the editor on the right](docs/notes-list.png)

Small things get lost behind other windows, like the command that starts a server or a short to-do list. FloatNotes keeps them in view. You write notes in one window, like the Notes app, and pin the ones you need so they sit above everything else.

<p>
  <img src="docs/card-yellow.png" width="250" alt="A yellow floating note with a dev server command">
  <img src="docs/card-blue.png" width="250" alt="A blue floating note with a to-do list">
  <img src="docs/card-green.png" width="250" alt="A green floating note with standup notes">
</p>

## What it does

- Keeps all your notes in one window, with search and a full size editor.
- Lets any note float as a small card above other windows, including full screen apps. The card follows you across desktop Spaces.
- Lets you move a card by its colored strip and resize it from any edge or corner.
- Saves as you type. Each card comes back in the same place, size and color after a restart.
- Has six colors for telling notes apart.
- Adds a menu bar icon, so you can add a note or hide the cards without opening the list.

## Install

You need macOS 13 or later and the Xcode command line tools. If you don't have the tools, run `xcode-select --install` first.

```bash
git clone https://github.com/gangmeipeter/FloatNotes.git
cd FloatNotes
./build.sh
cp -R FloatNotes.app /Applications/
open /Applications/FloatNotes.app
```

The build takes about a minute and has no dependencies.

There is no ready-made download yet. An app you build yourself opens without a Gatekeeper warning, and a downloaded one would need an Apple developer signature to do the same.

To start FloatNotes at login, open System Settings, go to General, then Login Items, and add it.

## How to use it

### The notes list

The list opens when you start the app. Notes are sorted by when you last edited them, newest first. A pin icon marks the ones that are floating.

Type in the search field to filter by title or text. Select a note to edit it on the right. The row of dots above the editor sets its color, the pin button floats it, and the trash button deletes it. You can also right-click a note in the list to float or delete it.

If you close the list, click the Dock icon or press Cmd+0 to get it back. Closing the list does not close your floating cards.

### Floating cards

A floating card is a small copy of the note. Edits you make on the card show up in the list, and the other way round.

Drag the colored strip to move a card. Drag any edge or corner to resize it. Click the title or the text to type.

The `...` button on the strip opens a menu where you can change the color, stop the card floating, find the note in the list, or delete it. Stop Floating only removes the card from the screen. The note stays in the list.

### Menu bar icon

The note icon in the menu bar opens the list, adds a floating note, and shows or hides all floating cards at once. Hiding is handy when you share your screen.

### Keyboard shortcuts

| Shortcut | What it does |
| --- | --- |
| Cmd+N | New note in the list |
| Cmd+Shift+N | New floating note |
| Cmd+0 | Open the notes list |
| Cmd+W | Close the notes list |
| Cmd+Q | Quit |

## Where notes are stored

Notes are plain JSON on your Mac:

```
~/Library/Application Support/FloatNotes/notes.json
```

FloatNotes makes no network requests and has no sync. To back up your notes or move them to another Mac, copy that file.

Each note in the file looks like this:

```json
{
  "id": "11111111-1111-4111-8111-111111111111",
  "title": "Dev server",
  "text": "npm run dev\nhttp://localhost:3000",
  "color": 0,
  "floating": true,
  "x": 160, "y": 420, "w": 260, "h": 230,
  "updatedAt": "2026-12-09T07:10:00Z"
}
```

`color` is a number from 0 to 5: yellow, orange, pink, purple, blue, green. `x`, `y`, `w` and `h` are the card's position and size on screen.

## Questions

### A card does not show over a full screen app

Cards are set up to show over full screen apps and on every Space. If one does not, please open an issue and say which app it was.

### I unplugged a monitor and a card is gone

Restart FloatNotes. A card whose saved position is off every screen moves back to the middle of the main one.

### Can I use bold text, checklists or images?

No. Notes are plain text for now.

### How do I uninstall it?

Quit the app and delete it from Applications. To delete your notes as well, remove the `~/Library/Application Support/FloatNotes` folder.

## Working on the code

The whole app is one file, [Sources/main.swift](Sources/main.swift), written in Swift with AppKit and SwiftUI. `build.sh` compiles it with `swiftc` and wraps the result in an app bundle, so you don't need an Xcode project. The icon is drawn by `scripts/make-icon.swift`.

Each floating card is an `NSPanel` at the floating window level, set to join all Spaces. The list window and the cards read from the same note objects, which is how an edit in one shows up in the other.

To try changes without touching your own notes, point the app at another folder:

```bash
FLOATNOTES_DATA_DIR=/tmp/floatnotes-demo FloatNotes.app/Contents/MacOS/FloatNotes
```

Issues and pull requests are welcome.

## License

MIT. See [LICENSE](LICENSE).
