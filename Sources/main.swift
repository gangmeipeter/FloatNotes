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
    var floating: Bool?
}

final class Note: ObservableObject, Identifiable {
    let id: UUID
    @Published var title: String { didSet { if title != oldValue { touch() } } }
    @Published var text: String { didSet { if text != oldValue { touch() } } }
    @Published var color: Int { didSet { onChange?() } }
    @Published var floating: Bool {
        didSet {
            if floating != oldValue {
                onFloatingChange?()
                onChange?()
            }
        }
    }
    @Published var updatedAt: Date
    var frame: NSRect
    var onChange: (() -> Void)?
    var onFloatingChange: (() -> Void)?

    init(data: NoteData) {
        id = data.id
        title = data.title
        text = data.text
        color = data.color
        floating = data.floating ?? true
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
                 w: frame.width, h: frame.height,
                 updatedAt: updatedAt, floating: floating)
    }
}

final class NoteStore: ObservableObject {
    @Published var notes: [Note] = []
    @Published var selection: UUID?

    var selected: Note? {
        notes.first { $0.id == selection }
    }
}

/// What the views can ask the app to do.
struct NoteActions {
    var newNote: () -> Void
    var newFloatingNote: () -> Void
    var delete: (Note) -> Void
    var showInList: (Note) -> Void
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

func timeLabel(_ date: Date) -> String {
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

// MARK: - Floating card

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
    let actions: NoteActions

    var body: some View {
        let palette = Palette.at(note.color)
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .trailing) {
                LinearGradient(colors: [palette.top, palette.bottom], startPoint: .top, endPoint: .bottom)
                DragHandle()
                Menu {
                    Button("Show in Notes List") { actions.showInList(note) }
                    Button("Stop Floating") { note.floating = false }
                    Button("New Floating Note", action: actions.newFloatingNote)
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
                    Button("Delete Note", role: .destructive) { actions.delete(note) }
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
}

// MARK: - Notes list window

struct NoteRow: View {
    @ObservedObject var note: Note

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(Palette.at(note.color).top)
                .frame(width: 9, height: 9)
            VStack(alignment: .leading, spacing: 3) {
                Text(note.title.isEmpty ? "New Note" : note.title)
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
                Text(timeLabel(note.updatedAt) + "  " + preview)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            if note.floating {
                Image(systemName: "pin.fill")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                    .help("Floating on screen")
            }
        }
        .padding(.vertical, 4)
    }

    private var preview: String {
        let line = note.text.split(separator: "\n", omittingEmptySubsequences: true).first
        return line.map(String.init) ?? "No text"
    }
}

struct NoteEditor: View {
    @ObservedObject var note: Note
    let actions: NoteActions

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                ForEach(Palette.all.indices, id: \.self) { index in
                    Button {
                        note.color = index
                    } label: {
                        Circle()
                            .fill(Palette.all[index].top)
                            .frame(width: 14, height: 14)
                            .overlay(
                                Circle().strokeBorder(Color.white, lineWidth: index == note.color ? 2 : 0)
                            )
                    }
                    .buttonStyle(.plain)
                    .help(Palette.all[index].name)
                }
                Spacer()
                Toggle(isOn: $note.floating) {
                    Label("Float on screen", systemImage: note.floating ? "pin.fill" : "pin")
                }
                .toggleStyle(.button)
                .help("Keep this note above all windows")
                Button {
                    actions.delete(note)
                } label: {
                    Image(systemName: "trash")
                }
                .help("Delete note")
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 10)

            Divider()

            TextField("Title", text: $note.title)
                .textFieldStyle(.plain)
                .font(.system(size: 22, weight: .bold))
                .padding(.horizontal, 20)
                .padding(.top, 16)

            Text(timeLabel(note.updatedAt))
                .font(.system(size: 11))
                .foregroundColor(.secondary)
                .padding(.horizontal, 20)
                .padding(.top, 4)

            TextEditor(text: $note.text)
                .font(.system(size: 14))
                .scrollContentBackground(.hidden)
                .padding(.horizontal, 15)
                .padding(.top, 8)
                .padding(.bottom, 10)
        }
    }
}

struct LibraryView: View {
    @ObservedObject var store: NoteStore
    let actions: NoteActions
    @State private var search = ""

    private var visibleNotes: [Note] {
        let sorted = store.notes.sorted { $0.updatedAt > $1.updatedAt }
        let query = search.trimmingCharacters(in: .whitespaces).lowercased()
        if query.isEmpty { return sorted }
        return sorted.filter {
            $0.title.lowercased().contains(query) || $0.text.lowercased().contains(query)
        }
    }

    var body: some View {
        HSplitView {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField("Search", text: $search)
                        .textFieldStyle(.plain)
                    Button(action: actions.newNote) {
                        Image(systemName: "square.and.pencil")
                    }
                    .buttonStyle(.borderless)
                    .help("New note")
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)

                Divider()

                List(selection: $store.selection) {
                    ForEach(visibleNotes) { note in
                        NoteRow(note: note)
                            .tag(note.id)
                            .contextMenu {
                                Button(note.floating ? "Stop Floating" : "Float on Screen") {
                                    note.floating.toggle()
                                }
                                Button("Delete Note", role: .destructive) { actions.delete(note) }
                            }
                    }
                }
                .listStyle(.sidebar)
            }
            .frame(minWidth: 220, idealWidth: 260, maxWidth: 380)

            Group {
                if let note = store.selected {
                    NoteEditor(note: note, actions: actions).id(note.id)
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "note.text")
                            .font(.system(size: 36))
                            .foregroundColor(.secondary)
                        Text(store.notes.isEmpty ? "No notes yet" : "Select a note")
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .frame(minWidth: 320, maxWidth: .infinity, maxHeight: .infinity)
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Floating panel

final class NotePanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let store = NoteStore()
    private var panels: [UUID: NotePanel] = [:]
    private var libraryWindow: NSWindow?
    private var statusItem: NSStatusItem!
    private var saveTimer: Timer?
    private var hidden = false

    private var actions: NoteActions {
        NoteActions(
            newNote: { [weak self] in self?.newListNote() },
            newFloatingNote: { [weak self] in self?.newFloatingNote() },
            delete: { [weak self] note in self?.delete(note) },
            showInList: { [weak self] note in self?.showLibrary(select: note.id) }
        )
    }

    private var fileURL: URL {
        // FLOATNOTES_DATA_DIR points the app at another folder, for demos and testing.
        let dir: URL
        if let custom = ProcessInfo.processInfo.environment["FLOATNOTES_DATA_DIR"], !custom.isEmpty {
            dir = URL(fileURLWithPath: custom, isDirectory: true)
        } else {
            dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("FloatNotes", isDirectory: true)
        }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("notes.json")
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildMenus()
        load()
        for note in store.notes { register(note) }
        let newest = store.notes.max { $0.updatedAt < $1.updatedAt }
        showLibrary(select: newest?.id)
    }

    func applicationWillTerminate(_ notification: Notification) {
        save()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    /// Clicking the Dock icon brings the list back.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showLibrary(select: nil)
        return false
    }

    // MARK: Menus

    private func buildMenus() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "note.text", accessibilityDescription: "FloatNotes")
        let menu = NSMenu()
        menu.addItem(withTitle: "Open Notes List", action: #selector(openLibrary), keyEquivalent: "").target = self
        menu.addItem(withTitle: "New Floating Note", action: #selector(newFloatingNote), keyEquivalent: "").target = self
        menu.addItem(withTitle: "Show / Hide Floating Notes", action: #selector(toggleAll), keyEquivalent: "").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit FloatNotes", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "")
        statusItem.menu = menu

        let main = NSMenu()

        let appItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "Hide FloatNotes", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "Quit FloatNotes", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu
        main.addItem(appItem)

        let fileItem = NSMenuItem()
        let file = NSMenu(title: "File")
        file.addItem(withTitle: "New Note", action: #selector(newListNote), keyEquivalent: "n").target = self
        let floatItem = file.addItem(withTitle: "New Floating Note", action: #selector(newFloatingNote), keyEquivalent: "n")
        floatItem.keyEquivalentModifierMask = [.command, .shift]
        floatItem.target = self
        file.addItem(.separator())
        file.addItem(withTitle: "Close Window", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        fileItem.submenu = file
        main.addItem(fileItem)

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

        let windowItem = NSMenuItem()
        let window = NSMenu(title: "Window")
        window.addItem(withTitle: "Notes List", action: #selector(openLibrary), keyEquivalent: "0").target = self
        window.addItem(withTitle: "Show / Hide Floating Notes", action: #selector(toggleAll), keyEquivalent: "").target = self
        windowItem.submenu = window
        main.addItem(windowItem)

        NSApp.mainMenu = main
    }

    // MARK: Notes list window

    @objc private func openLibrary() {
        showLibrary(select: nil)
    }

    private func showLibrary(select id: UUID?) {
        if let id = id { store.selection = id }
        if libraryWindow == nil {
            let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 820, height: 540),
                                  styleMask: [.titled, .closable, .miniaturizable, .resizable],
                                  backing: .buffered, defer: false)
            window.title = "FloatNotes"
            window.isReleasedWhenClosed = false
            window.appearance = NSAppearance(named: .darkAqua)
            window.minSize = NSSize(width: 560, height: 340)
            window.contentView = NSHostingView(rootView: LibraryView(store: store, actions: actions))
            window.center()
            window.setFrameAutosaveName("FloatNotesLibrary")
            libraryWindow = window
        }
        NSApp.activate(ignoringOtherApps: true)
        libraryWindow?.makeKeyAndOrderFront(nil)
    }

    // MARK: Notes

    private func makeNote(floating: Bool) -> Note {
        let screen = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1200, height: 800)
        let offset = Double(panels.count % 8) * 26
        let data = NoteData(id: UUID(), title: "", text: "", color: 0,
                            x: screen.midX - 130 + offset, y: screen.midY - 20 - offset,
                            w: 260, h: 240, updatedAt: Date(), floating: floating)
        let note = Note(data: data)
        store.notes.append(note)
        register(note)
        scheduleSave()
        return note
    }

    @objc private func newListNote() {
        let note = makeNote(floating: false)
        showLibrary(select: note.id)
    }

    @objc private func newFloatingNote() {
        let note = makeNote(floating: true)
        if hidden { toggleAll() }
        panels[note.id]?.makeKeyAndOrderFront(nil)
    }

    /// Hook a note up to saving and to its floating card.
    private func register(_ note: Note) {
        note.onChange = { [weak self] in self?.scheduleSave() }
        note.onFloatingChange = { [weak self, weak note] in
            if let note = note { self?.syncPanel(note) }
        }
        syncPanel(note)
    }

    /// Open or close the floating card so it matches note.floating.
    private func syncPanel(_ note: Note) {
        if note.floating {
            if panels[note.id] == nil { openPanel(note) }
        } else {
            panels[note.id]?.close()
            panels[note.id] = nil
        }
    }

    private func openPanel(_ note: Note) {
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

        let host = NSHostingView(rootView: NoteCard(note: note, actions: actions))
        host.sizingOptions = []
        panel.contentView = host
        panel.setFrame(onScreen(note.frame), display: true)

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
        if store.selection == note.id { store.selection = nil }
        store.notes.removeAll { $0.id == note.id }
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
        guard let panel = notification.object as? NotePanel,
              let raw = panel.identifier?.rawValue,
              let id = UUID(uuidString: raw),
              let note = store.notes.first(where: { $0.id == id }) else { return }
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
            store.notes = saved.map { Note(data: $0) }
        }
    }

    private func scheduleSave() {
        // Also refreshes the list order and previews.
        store.objectWillChange.send()
        saveTimer?.invalidate()
        saveTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: false) { [weak self] _ in
            self?.save()
        }
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted]
        if let data = try? encoder.encode(store.notes.map { $0.data }) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
