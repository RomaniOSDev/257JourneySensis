import Foundation

struct AchievementDefinition: Identifiable {
    let id: String
    let title: String
    let detail: String
    let symbolName: String
}

enum AchievementCatalog {
    static let all: [AchievementDefinition] = [
        AchievementDefinition(
            id: "first_destination",
            title: "First Destination",
            detail: "Added the first destination to your wishlist.",
            symbolName: "mappin.circle.fill"
        ),
        AchievementDefinition(
            id: "globetrotter",
            title: "Globetrotter",
            detail: "Added ten destinations to your wishlist.",
            symbolName: "globe.europe.africa.fill"
        ),
        AchievementDefinition(
            id: "master_packer",
            title: "Master Packer",
            detail: "Completed five packing checklists.",
            symbolName: "suitcase.fill"
        ),
        AchievementDefinition(
            id: "frequent_traveler",
            title: "Frequent Traveler",
            detail: "Completed twenty trips using the app.",
            symbolName: "airplane.circle.fill"
        ),
        AchievementDefinition(
            id: "power_user",
            title: "Power User",
            detail: "Reached 50 items.",
            symbolName: "star.circle.fill"
        ),
        AchievementDefinition(
            id: "active_user",
            title: "Active User",
            detail: "Completed 10 sessions.",
            symbolName: "bolt.circle.fill"
        ),
        AchievementDefinition(
            id: "dedicated_user",
            title: "Dedicated User",
            detail: "Completed 50 sessions.",
            symbolName: "flame.circle.fill"
        ),
        AchievementDefinition(
            id: "three_day_streak",
            title: "Three-Day Streak",
            detail: "Used the app 3 days in a row.",
            symbolName: "calendar.circle.fill"
        )
    ]
}
