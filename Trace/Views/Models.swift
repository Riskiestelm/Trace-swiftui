import Foundation

enum AccountType: String, Codable, CaseIterable, Identifiable {
    case work = "Work"
    case personal = "Personal"

    var id: String { rawValue }
}

enum TextureType: String, Codable, CaseIterable, Identifiable {
    case matte = "Matte"
    case neon = "Neon"
    case recycled = "Recycled"
    case vellum = "Vellum"

    var id: String { rawValue }
}

struct TaskItem: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var isCompleted: Bool

    init(id: UUID = UUID(), title: String, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
    }
}

struct Note: Identifiable, Codable, Equatable {
    let id: UUID
    var account: AccountType
    var title: String
    var texture: TextureType
    var createdAt: Date
    var updatedAt: Date
    var tasks: [TaskItem]
    var isPinned: Bool

    init(id: UUID = UUID(), account: AccountType, title: String = "New Note", texture: TextureType = .matte, createdAt: Date = .now, updatedAt: Date = .now, tasks: [TaskItem] = [], isPinned: Bool = false) {
        self.id = id
        self.account = account
        self.title = title
        self.texture = texture
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.tasks = tasks
        self.isPinned = isPinned
    }

    var completedCount: Int { tasks.filter { $0.isCompleted }.count }
    var progressSummary: String { "\(completedCount) / \(tasks.count) complete" }

    var normalizedTitle: String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "New Note" : trimmed
    }

    var windowTitle: String { "\(account.rawValue) — \(normalizedTitle)" }
}

final class NotesStore {
    private(set) var notes: [UUID: Note] = [:]

    func createNew(account: AccountType) -> Note {
        let note = Note(account: account)
        notes[note.id] = note
        return note
    }

    func update(_ note: Note) {
        var updated = note
        updated.updatedAt = .now
        notes[note.id] = updated
    }

    func note(by id: UUID) -> Note? { notes[id] }

    func archive(noteID: UUID) {
        notes.removeValue(forKey: noteID)
        // TODO: hook for future persistence of archived state
    }
}
