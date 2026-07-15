import Foundation

struct Destination: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var country: String
    var note: String
    var date: Date
    var visited: Bool

    init(
        id: UUID = UUID(),
        name: String,
        country: String,
        note: String,
        date: Date,
        visited: Bool = false
    ) {
        self.id = id
        self.name = name
        self.country = country
        self.note = note
        self.date = date
        self.visited = visited
    }
}
