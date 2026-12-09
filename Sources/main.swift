import AppKit
import SwiftUI

// MARK: - Model

struct NoteData: Codable {
    var id: UUID
    var title: String
    var text: String
    var color: Int
    var x: Double
    var y: Double
    var w: Double
    var h: Double
    var updatedAt: Date
}

final class Note: ObservableObject {
    let id: UUID
    @Published var title: String { didSet { if title != oldValue { touch() } } }
    @Published var text: String { didSet { if text != oldValue { touch() } } }
    @Published var color: Int { didSet { onChange?() } }
    @Published var updatedAt: Date
    var frame: NSRect
    var onChange: (() -> Void)?

    init(data: NoteData) {
        id = data.id
        title = data.title
        text = data.text
        color = data.color
        updatedAt = data.updatedAt
        frame = NSRect(x: data.x, y: data.y, width: data.w, height: data.h)
    }

    private func touch() {
        updatedAt = Date()
        onChange?()
    }

    var data: NoteData {
        NoteData(id: id, title: title, text: text, color: color,
                 x: frame.origin.x, y: frame.origin.y,
                 w: frame.width, h: frame.height, updatedAt: updatedAt)
    }
}

struct Palette {
    let name: String
    let top: Color
    let bottom: Color

    static let all: [Palette] = [
        Palette(name: "Yellow", top: Color(red: 0.86, green: 0.68, blue: 0.00), bottom: Color(red: 0.72, green: 0.50, blue: 0.02)),
        Palette(name: "Orange", top: Color(red: 0.95, green: 0.52, blue: 0.14), bottom: Color(red: 0.78, green: 0.36, blue: 0.08)),
        Palette(name: "Pink", top: Color(red: 0.93, green: 0.36, blue: 0.55), bottom: Color(red: 0.74, green: 0.22, blue: 0.42)),
        Palette(name: "Purple", top: Color(red: 0.62, green: 0.42, blue: 0.92), bottom: Color(red: 0.45, green: 0.28, blue: 0.74)),
        Palette(name: "Blue", top: Color(red: 0.25, green: 0.58, blue: 0.96), bottom: Color(red: 0.14, green: 0.42, blue: 0.78)),
        Palette(name: "Green", top: Color(red: 0.30, green: 0.74, blue: 0.42), bottom: Color(red: 0.18, green: 0.56, blue: 0.30)),
    ]

    static func at(_ index: Int) -> Palette {
        all[max(0, min(all.count - 1, index))]
    }
}

// MARK: - Card view

/// The colored strip. Dragging it moves the window.
struct DragHandle: NSViewRepresentable {
    final class HandleView: NSView {
        override func mouseDown(with event: NSEvent) {
            window?.performDrag(with: event)
        }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    }
    func makeNSView(context: Context) -> NSView { HandleView() }
    func updateNSView(_ nsView: NSView, context: Context) {}
}

struct NoteCard: View {
    @ObservedObject var note: Note
    let onNew: () -> Void
    let onDelete: () -> Void

    var body: some View {
        let palette = Palette.at(note.color)
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .trailing) {
                LinearGradient(colors: [palette.top, palette.bottom], startPoint: .top, endPoint: .bottom)
                DragHandle()
                Menu {
                    Button("New Note", action: onNew)
                    Divider()
                    ForEach(Palette.all.indices, id: \.self) { index in
                        Button {
                            note.color = index
                        } label: {
                            if index == note.color {
                                Label(Palette.all[index].name, systemImage: "checkmark")
                            } else {
                                Text(Palette.all[index].name)
                            }
                        }
                    }
                    Divider()
                    Button("Delete Note", role: .destructive, action: onDelete)
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.black.opacity(0.55))
                        .frame(width: 28, height: 24)
                        .contentShape(Rectangle())
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .padding(.trailing, 8)
            }
            .frame(height: 36)

            TextField("Title", text: $note.title)
                .textFieldStyle(.plain)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white.opacity(0.92))
                .padding(.horizontal, 14)
                .padding(.top, 12)

            TextEditor(text: $note.text)
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.72))
                .scrollContentBackground(.hidden)
                .padding(.horizontal, 9)
                .padding(.top, 4)

            Text(timeLabel(note.updatedAt))
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.4))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.12, green: 0.12, blue: 0.125))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
        )
        .preferredColorScheme(.dark)
    }

    private func timeLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        if Calendar.current.isDateInToday(date) {
            formatter.dateStyle = .none
            formatter.timeStyle = .short
        } else {
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
        }
        return formatter.string(from: date)
    }
}

// MARK: - Floating panel

final class NotePanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var notes: [Note] = []
    private var panels: [UUID: NotePanel] = [:]
    private var statusItem: NSStatusItem!
    private var saveTimer: Timer?
    private var hidden = false

    private var fileURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("FloatNotes", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("notes.json")
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildMenus()
        load()
        if notes.isEmpty {
            newNote()
        } else {
            for note in notes { open(note) }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        save()
    }

    // MARK: Menus

    private func buildMenus() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "note.text", accessibilityDescription: "FloatNotes")
        let menu = NSMenu()
        menu.addItem(withTitle: "New Note", action: #selector(newNote), keyEquivalent: "n").target = self
        menu.addItem(withTitle: "Show / Hide All", action: #selector(toggleAll), keyEquivalent: "h").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit FloatNotes", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem.menu = menu

        // Hidden main menu so Cmd+C / V / X / A / Z work inside notes.
        let main = NSMenu()
        let editItem = NSMenuItem()
        let edit = NSMenu(title: "Edit")
        edit.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        let redo = edit.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "z")
        redo.keyEquivalentModifierMask = [.command, .shift]
        edit.addItem(.separator())
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editItem.submenu = edit
        main.addItem(editItem)
        NSApp.mainMenu = main
    }

    // MARK: Notes

    @objc private func newNote() {
        let screen = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1200, height: 800)
        let offset = Double(notes.count % 8) * 26
        let data = NoteData(id: UUID(), title: "", text: "", color: 0,
                            x: screen.midX - 130 + offset, y: screen.midY - 20 - offset,
                            w: 260, h: 240, updatedAt: Date())
        let note = Note(data: data)
        notes.append(note)
        open(note)
        if hidden { toggleAll() }
        panels[note.id]?.makeKeyAndOrderFront(nil)
        scheduleSave()
    }

    private func open(_ note: Note) {
        let panel = NotePanel(contentRect: note.frame,
                              styleMask: [.borderless, .resizable, .nonactivatingPanel],
                              backing: .buffered, defer: false)
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        panel.isFloatingPanel = true
        panel.becomesKeyOnlyIfNeeded = true
        panel.isReleasedWhenClosed = false
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.minSize = NSSize(width: 150, height: 120)
        panel.delegate = self
        panel.identifier = NSUserInterfaceItemIdentifier(note.id.uuidString)

        let card = NoteCard(note: note,
                            onNew: { [weak self] in self?.newNote() },
                            onDelete: { [weak self, weak note] in
                                if let note = note { self?.delete(note) }
                            })
        let host = NSHostingView(rootView: card)
        host.sizingOptions = []
        panel.contentView = host
        panel.setFrame(onScreen(note.frame), display: true)

        note.onChange = { [weak self] in self?.scheduleSave() }
        panels[note.id] = panel
        if !hidden { panel.orderFrontRegardless() }
    }

    /// Pull a note back if its saved spot is off every screen (monitor unplugged).
    private func onScreen(_ frame: NSRect) -> NSRect {
        for screen in NSScreen.screens where screen.frame.intersects(frame) {
            return frame
        }
        guard let visible = NSScreen.main?.visibleFrame else { return frame }
        var moved = frame
        moved.origin = NSPoint(x: visible.midX - frame.width / 2, y: visible.midY - frame.height / 2)
        return moved
    }

    private func delete(_ note: Note) {
        panels[note.id]?.close()
        panels[note.id] = nil
        notes.removeAll { $0.id == note.id }
        scheduleSave()
    }

    @objc private func toggleAll() {
        hidden.toggle()
        for panel in panels.values {
            if hidden { panel.orderOut(nil) } else { panel.orderFrontRegardless() }
        }
    }

    // MARK: Window tracking

    func windowDidMove(_ notification: Notification) { track(notification) }
    func windowDidResize(_ notification: Notification) { track(notification) }

    private func track(_ notification: Notification) {
        guard let panel = notification.object as? NSPanel,
              let raw = panel.identifier?.rawValue,
              let id = UUID(uuidString: raw),
              let note = notes.first(where: { $0.id == id }) else { return }
        note.frame = panel.frame
        panel.invalidateShadow()
        scheduleSave()
    }

    // MARK: Storage

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let saved = try? decoder.decode([NoteData].self, from: data) {
            notes = saved.map { Note(data: $0) }
        }
    }

    private func scheduleSave() {
        saveTimer?.invalidate()
        saveTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: false) { [weak self] _ in
            self?.save()
        }
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted]
        if let data = try? encoder.encode(notes.map { $0.data }) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
