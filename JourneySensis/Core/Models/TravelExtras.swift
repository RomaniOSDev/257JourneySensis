import Foundation

struct BudgetEntry: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var amount: Double
    var note: String
    var date: Date
    var destinationName: String

    init(
        id: UUID = UUID(),
        title: String,
        amount: Double,
        note: String = "",
        date: Date = Date(),
        destinationName: String = ""
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.note = note
        self.date = date
        self.destinationName = destinationName
    }
}

enum DaySlot: String, Codable, CaseIterable, Identifiable {
    case morning
    case afternoon
    case evening

    var id: String { rawValue }

    var title: String {
        switch self {
        case .morning: return "Morning"
        case .afternoon: return "Afternoon"
        case .evening: return "Evening"
        }
    }
}

struct DayPlanItem: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var note: String
    var date: Date
    var slot: DaySlot
    var isDone: Bool
    var destinationName: String

    init(
        id: UUID = UUID(),
        title: String,
        note: String = "",
        date: Date = Date(),
        slot: DaySlot = .morning,
        isDone: Bool = false,
        destinationName: String = ""
    ) {
        self.id = id
        self.title = title
        self.note = note
        self.date = date
        self.slot = slot
        self.isDone = isDone
        self.destinationName = destinationName
    }
}

struct DocumentItem: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var note: String
    var isReady: Bool

    init(id: UUID = UUID(), title: String, note: String = "", isReady: Bool = false) {
        self.id = id
        self.title = title
        self.note = note
        self.isReady = isReady
    }
}

enum PackingTemplate: String, CaseIterable, Identifiable {
    case beach
    case city
    case business
    case hiking

    var id: String { rawValue }

    var title: String {
        switch self {
        case .beach: return "Beach"
        case .city: return "City"
        case .business: return "Business"
        case .hiking: return "Hiking"
        }
    }

    var symbolName: String {
        switch self {
        case .beach: return "sun.max.fill"
        case .city: return "building.2.fill"
        case .business: return "briefcase.fill"
        case .hiking: return "figure.hiking"
        }
    }

    var categories: [(title: String, items: [String])] {
        switch self {
        case .beach:
            return [
                ("Clothing", ["Swimwear", "Light shirts", "Sandals", "Hat"]),
                ("Toiletries", ["Sunscreen", "After-sun lotion", "Lip balm"]),
                ("Essentials", ["Towel", "Sunglasses", "Reusable bottle"])
            ]
        case .city:
            return [
                ("Clothing", ["Comfortable shoes", "Jacket", "Day outfits"]),
                ("Toiletries", ["Toothbrush", "Deodorant", "Hand sanitizer"]),
                ("Essentials", ["Power bank", "City map notes", "Day bag"])
            ]
        case .business:
            return [
                ("Clothing", ["Blazer", "Dress shirts", "Formal shoes"]),
                ("Toiletries", ["Travel iron spray", "Hair product", "Cologne"]),
                ("Essentials", ["Laptop", "Chargers", "Business cards"])
            ]
        case .hiking:
            return [
                ("Clothing", ["Hiking boots", "Layers", "Rain jacket"]),
                ("Toiletries", ["Blister kit", "Insect repellent", "Soap"]),
                ("Essentials", ["First aid kit", "Headlamp", "Trail snacks"])
            ]
        }
    }
}

enum TripTimelineStage: String {
    case planned = "Planned"
    case packing = "Packing"
    case ready = "Ready"
    case visited = "Visited"
}
