import SwiftUI
import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var launcherWindow: NSWindow?
    private var mainMenuWindow: NSWindow?

    // Registry of open note windows keyed by note id
    private var noteWindows: [UUID: NSWindow] = [:]

    // Simple in-memory notes store
    private var notesStore = NotesStore()

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Force Trace to use a fixed light appearance regardless of macOS theme.
        NSApp.appearance = NSAppearance(named: .aqua)

        NSApp.setActivationPolicy(.accessory)
        createLauncherWindow()
    }

    // MARK: - Launcher
    private func createLauncherWindow() {
        let view = NSHostingView(rootView: LauncherView(onTap: { [weak self] in
            self?.toggleMainMenu()
        }))

        let origin = launcherBottomLeftOrigin()
        let window = NSWindow(contentRect: NSRect(x: origin.x, y: origin.y, width: 64, height: 64),
                              styleMask: [.borderless],
                              backing: .buffered,
                              defer: false)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.level = .floating
        // Stay in active space behavior only (no cursor-follow logic).
        window.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        window.ignoresMouseEvents = false
        window.isMovable = false
        window.contentView = view
        window.makeKeyAndOrderFront(nil)
        launcherWindow = window
    }

    private func launcherBottomLeftOrigin() -> NSPoint {
        let screen = activeScreenForLauncher()
        let visible = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1280, height: 720)
        return NSPoint(x: visible.minX + 20, y: visible.minY + 20)
    }

    private func activeScreenForLauncher() -> NSScreen? {
        if let keyScreen = NSApp.keyWindow?.screen {
            return keyScreen
        }

        let mouse = NSEvent.mouseLocation
        if let mouseScreen = NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) }) {
            return mouseScreen
        }

        return NSScreen.main
    }

    private func toggleMainMenu() {
        if let existing = mainMenuWindow {
            if existing.isVisible {
                existing.orderOut(nil)
            } else {
                launcherWindow?.setFrameOrigin(launcherBottomLeftOrigin())
                positionMainMenu(above: launcherWindow, menu: existing)
                existing.orderFront(nil)
                NSApp.activate(ignoringOtherApps: true)
            }
            return
        }

        // Create non-movable popover-style menu above launcher.
        let menuView = MainMenuView(
            createWorkNote: { [weak self] in
                self?.createNewNote(account: .work)
                self?.mainMenuWindow?.orderOut(nil)
            },
            createPersonalNote: { [weak self] in
                self?.createNewNote(account: .personal)
                self?.mainMenuWindow?.orderOut(nil)
            }
        )
        let hosting = NSHostingView(rootView: menuView)
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 320, height: 170),
                              styleMask: [.borderless],
                              backing: .buffered,
                              defer: false)
        window.level = .floating
        window.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        window.contentView = hosting
        window.isReleasedWhenClosed = false
        window.isMovable = false
        window.hasShadow = true
        window.backgroundColor = .clear
        window.isOpaque = false

        launcherWindow?.setFrameOrigin(launcherBottomLeftOrigin())
        positionMainMenu(above: launcherWindow, menu: window)
        window.orderFront(nil)
        mainMenuWindow = window
        NSApp.activate(ignoringOtherApps: true)
    }

    private func positionMainMenu(above launcher: NSWindow?, menu: NSWindow) {
        guard let launcher else { return }
        let launcherFrame = launcher.frame
        let menuSize = menu.frame.size
        let x = launcherFrame.minX
        let y = launcherFrame.maxY + 10
        menu.setFrameOrigin(NSPoint(x: x, y: y))

        // Keep menu inside visible screen bounds.
        if let screen = launcher.screen ?? NSScreen.main {
            var frame = menu.frame
            let visible = screen.visibleFrame
            frame.origin.x = max(visible.minX + 8, min(frame.origin.x, visible.maxX - menuSize.width - 8))
            frame.origin.y = max(visible.minY + 8, min(frame.origin.y, visible.maxY - menuSize.height - 8))
            menu.setFrame(frame, display: true)
        }
    }

    // MARK: - Notes
    private func createNewNote(account: AccountType) {
        let note = notesStore.createNew(account: account)
        let view = NewWindowView(note: note,
                                 onClose: { [weak self] in self?.archive(noteID: note.id) },
                                 onPinToggle: { [weak self] pinned in self?.setPinned(pinned, for: note.id) },
                                 onUpdate: { [weak self] updated in self?.updateNote(updated) })
        let hosting = NSHostingController(rootView: view)
        let window = NSWindow(contentViewController: hosting)
        window.setContentSize(NSSize(width: 520, height: 520))
        window.title = note.windowTitle
        window.isReleasedWhenClosed = false
        window.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        window.level = note.isPinned ? .floating : .normal
        window.tabbingMode = .disallowed

        if let origin = nextNoteWindowOrigin(windowSize: NSSize(width: 520, height: 520)) {
            window.setFrameOrigin(origin)
        } else {
            window.center()
        }

        window.makeKeyAndOrderFront(nil)
        noteWindows[note.id] = window
        NSApp.activate(ignoringOtherApps: true)
    }

    private func nextNoteWindowOrigin(windowSize: NSSize) -> NSPoint? {
        let anchor = NSApp.keyWindow ?? noteWindows.values.first
        guard let anchor else { return nil }

        let offsets: [NSPoint] = [
            NSPoint(x: 26, y: -22),
            NSPoint(x: -30, y: 24),
            NSPoint(x: 38, y: -34),
            NSPoint(x: -42, y: 30),
            NSPoint(x: 18, y: -48)
        ]

        let offset = offsets[noteWindows.count % offsets.count]
        var origin = NSPoint(x: anchor.frame.origin.x + offset.x, y: anchor.frame.origin.y + offset.y)

        if let screen = anchor.screen ?? NSScreen.main {
            let visible = screen.visibleFrame
            origin.x = max(visible.minX + 8, min(origin.x, visible.maxX - windowSize.width - 8))
            origin.y = max(visible.minY + 8, min(origin.y, visible.maxY - windowSize.height - 8))
        }

        return origin
    }

    private func updateNote(_ note: Note) {
        notesStore.update(note)
        noteWindows[note.id]?.title = note.windowTitle
    }

    private func setPinned(_ pinned: Bool, for id: UUID) {
        guard let window = noteWindows[id] else { return }
        window.level = pinned ? .floating : .normal
        if var note = notesStore.note(by: id) {
            note.isPinned = pinned
            updateNote(note)
        }
    }

    private func archive(noteID: UUID) {
        if let window = noteWindows.removeValue(forKey: noteID) {
            window.close()
        }
        notesStore.archive(noteID: noteID)
    }
}
