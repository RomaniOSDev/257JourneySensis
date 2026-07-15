import Foundation

struct ChecklistItem: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var isDone: Bool

    init(id: UUID = UUID(), title: String, isDone: Bool = false) {
        self.id = id
        self.title = title
        self.isDone = isDone
    }
}

struct Checklist: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var items: [ChecklistItem]
    var completed: Bool

    init(
        id: UUID = UUID(),
        title: String,
        items: [ChecklistItem] = [],
        completed: Bool = false
    ) {
        self.id = id
        self.title = title
        self.items = items
        self.completed = completed
    }
}
