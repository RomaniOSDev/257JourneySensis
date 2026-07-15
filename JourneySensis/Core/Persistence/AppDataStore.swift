import Foundation
import Combine

final class AppDataStore: ObservableObject {
    static let shared = AppDataStore()

    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private enum Keys {
        static let hasSeenOnboarding = "hasSeenOnboarding"
        static let totalSessionsCompleted = "totalSessionsCompleted"
        static let totalMinutesUsed = "totalMinutesUsed"
        static let streakDays = "streakDays"
        static let lastActivityDate = "lastActivityDate"
        static let achievementsUnlocked = "achievementsUnlocked"
        static let destinations = "destinations"
        static let destinationsAdded = "destinationsAdded"
        static let checklists = "checklists"
        static let checklistsCompleted = "checklistsCompleted"
        static let tripsCompleted = "tripsCompleted"
        static let lastEditedDate = "lastEditedDate"
        static let favoritePhrases = "favoritePhrases"
        static let budgetEntries = "budgetEntries"
        static let dayPlanItems = "dayPlanItems"
        static let documentItems = "documentItems"
        static let packReminderEnabled = "packReminderEnabled"
        static let reminderDismissedDate = "reminderDismissedDate"
    }

    @Published var hasSeenOnboarding: Bool {
        didSet { defaults.set(hasSeenOnboarding, forKey: Keys.hasSeenOnboarding) }
    }

    @Published var totalSessionsCompleted: Int {
        didSet { defaults.set(totalSessionsCompleted, forKey: Keys.totalSessionsCompleted) }
    }

    @Published var totalMinutesUsed: Int {
        didSet { defaults.set(totalMinutesUsed, forKey: Keys.totalMinutesUsed) }
    }

    @Published var streakDays: Int {
        didSet { defaults.set(streakDays, forKey: Keys.streakDays) }
    }

    @Published var lastActivityDate: Date? {
        didSet {
            if let lastActivityDate {
                defaults.set(lastActivityDate, forKey: Keys.lastActivityDate)
            } else {
                defaults.removeObject(forKey: Keys.lastActivityDate)
            }
        }
    }

    @Published var achievementsUnlocked: [String: Date] {
        didSet { saveCodable(achievementsUnlocked, key: Keys.achievementsUnlocked) }
    }

    @Published var destinations: [Destination] {
        didSet { saveCodable(destinations, key: Keys.destinations) }
    }

    @Published var destinationsAdded: Int {
        didSet { defaults.set(destinationsAdded, forKey: Keys.destinationsAdded) }
    }

    @Published var checklists: [Checklist] {
        didSet { saveCodable(checklists, key: Keys.checklists) }
    }

    @Published var checklistsCompleted: Int {
        didSet { defaults.set(checklistsCompleted, forKey: Keys.checklistsCompleted) }
    }

    @Published var tripsCompleted: Int {
        didSet { defaults.set(tripsCompleted, forKey: Keys.tripsCompleted) }
    }

    @Published var lastEditedDate: Date? {
        didSet {
            if let lastEditedDate {
                defaults.set(lastEditedDate, forKey: Keys.lastEditedDate)
            } else {
                defaults.removeObject(forKey: Keys.lastEditedDate)
            }
        }
    }

    @Published var favoritePhrases: [String] {
        didSet { saveCodable(favoritePhrases, key: Keys.favoritePhrases) }
    }

    @Published var budgetEntries: [BudgetEntry] {
        didSet { saveCodable(budgetEntries, key: Keys.budgetEntries) }
    }

    @Published var dayPlanItems: [DayPlanItem] {
        didSet { saveCodable(dayPlanItems, key: Keys.dayPlanItems) }
    }

    @Published var documentItems: [DocumentItem] {
        didSet { saveCodable(documentItems, key: Keys.documentItems) }
    }

    @Published var packReminderEnabled: Bool {
        didSet { defaults.set(packReminderEnabled, forKey: Keys.packReminderEnabled) }
    }

    @Published var reminderDismissedDate: Date? {
        didSet {
            if let reminderDismissedDate {
                defaults.set(reminderDismissedDate, forKey: Keys.reminderDismissedDate)
            } else {
                defaults.removeObject(forKey: Keys.reminderDismissedDate)
            }
        }
    }

    @Published var pendingAchievementIds: [String] = []
    @Published var showPackReminderBanner = false

    private init() {
        hasSeenOnboarding = defaults.bool(forKey: Keys.hasSeenOnboarding)
        totalSessionsCompleted = defaults.integer(forKey: Keys.totalSessionsCompleted)
        totalMinutesUsed = defaults.integer(forKey: Keys.totalMinutesUsed)
        streakDays = defaults.integer(forKey: Keys.streakDays)
        lastActivityDate = defaults.object(forKey: Keys.lastActivityDate) as? Date
        destinationsAdded = defaults.integer(forKey: Keys.destinationsAdded)
        checklistsCompleted = defaults.integer(forKey: Keys.checklistsCompleted)
        tripsCompleted = defaults.integer(forKey: Keys.tripsCompleted)
        lastEditedDate = defaults.object(forKey: Keys.lastEditedDate) as? Date
        packReminderEnabled = defaults.object(forKey: Keys.packReminderEnabled) as? Bool ?? true
        reminderDismissedDate = defaults.object(forKey: Keys.reminderDismissedDate) as? Date

        achievementsUnlocked = Self.loadCodable(key: Keys.achievementsUnlocked, defaults: defaults) ?? [:]
        destinations = Self.loadCodable(key: Keys.destinations, defaults: defaults) ?? []
        checklists = Self.loadCodable(key: Keys.checklists, defaults: defaults) ?? Self.defaultChecklists()
        favoritePhrases = Self.loadCodable(key: Keys.favoritePhrases, defaults: defaults) ?? []
        budgetEntries = Self.loadCodable(key: Keys.budgetEntries, defaults: defaults) ?? []
        dayPlanItems = Self.loadCodable(key: Keys.dayPlanItems, defaults: defaults) ?? []
        documentItems = Self.loadCodable(key: Keys.documentItems, defaults: defaults) ?? Self.defaultDocuments()

        refreshPackReminder()
    }

    func completeOnboarding() {
        hasSeenOnboarding = true
        recordActivity()
    }

    func addDestination(_ destination: Destination) {
        destinations.insert(destination, at: 0)
        destinationsAdded += 1
        recordActivity()
        evaluateAchievements()
        refreshPackReminder()
    }

    func updateDestination(_ destination: Destination) {
        guard let index = destinations.firstIndex(where: { $0.id == destination.id }) else { return }
        destinations[index] = destination
        recordActivity()
        refreshPackReminder()
    }

    func deleteDestination(_ destination: Destination) {
        destinations.removeAll { $0.id == destination.id }
        recordActivity()
        refreshPackReminder()
    }

    func markVisited(_ destination: Destination) {
        guard let index = destinations.firstIndex(where: { $0.id == destination.id }) else { return }
        if !destinations[index].visited {
            destinations[index].visited = true
            tripsCompleted += 1
            totalSessionsCompleted += 1
            recordActivity()
            evaluateAchievements()
            refreshPackReminder()
        }
    }

    func addChecklistCategory(title: String) {
        checklists.append(Checklist(title: title))
        lastEditedDate = Date()
        recordActivity()
    }

    func addChecklistItem(categoryId: UUID, title: String) {
        guard let index = checklists.firstIndex(where: { $0.id == categoryId }) else { return }
        checklists[index].items.append(ChecklistItem(title: title))
        lastEditedDate = Date()
        recordActivity()
        refreshPackReminder()
    }

    func toggleChecklistItem(categoryId: UUID, itemId: UUID) {
        guard let categoryIndex = checklists.firstIndex(where: { $0.id == categoryId }),
              let itemIndex = checklists[categoryIndex].items.firstIndex(where: { $0.id == itemId }) else { return }

        checklists[categoryIndex].items[itemIndex].isDone.toggle()
        lastEditedDate = Date()

        let allDone = !checklists[categoryIndex].items.isEmpty
            && checklists[categoryIndex].items.allSatisfy(\.isDone)

        if allDone && !checklists[categoryIndex].completed {
            checklists[categoryIndex].completed = true
            checklistsCompleted += 1
            totalSessionsCompleted += 1
            evaluateAchievements()
        } else if !allDone {
            checklists[categoryIndex].completed = false
        }

        recordActivity()
        refreshPackReminder()
    }

    func deleteChecklistItem(categoryId: UUID, itemId: UUID) {
        guard let categoryIndex = checklists.firstIndex(where: { $0.id == categoryId }) else { return }
        checklists[categoryIndex].items.removeAll { $0.id == itemId }
        lastEditedDate = Date()
        recordActivity()
        refreshPackReminder()
    }

    func deleteChecklist(categoryId: UUID) {
        checklists.removeAll { $0.id == categoryId }
        lastEditedDate = Date()
        recordActivity()
        refreshPackReminder()
    }

    func moveChecklistItem(categoryId: UUID, from source: IndexSet, to destination: Int) {
        guard let categoryIndex = checklists.firstIndex(where: { $0.id == categoryId }) else { return }
        checklists[categoryIndex].items.move(fromOffsets: source, toOffset: destination)
        lastEditedDate = Date()
    }

    func applyPackingTemplate(_ template: PackingTemplate) {
        for category in template.categories {
            if let index = checklists.firstIndex(where: { $0.title.caseInsensitiveCompare(category.title) == .orderedSame }) {
                for itemTitle in category.items {
                    let exists = checklists[index].items.contains {
                        $0.title.caseInsensitiveCompare(itemTitle) == .orderedSame
                    }
                    if !exists {
                        checklists[index].items.append(ChecklistItem(title: itemTitle))
                    }
                }
                checklists[index].completed = false
            } else {
                let items = category.items.map { ChecklistItem(title: $0) }
                checklists.append(Checklist(title: category.title, items: items))
            }
        }
        lastEditedDate = Date()
        recordActivity()
        refreshPackReminder()
    }

    func packingListShareText() -> String {
        var lines: [String] = ["Packing List"]
        for checklist in checklists {
            lines.append("")
            lines.append(checklist.title)
            if checklist.items.isEmpty {
                lines.append("- (no items)")
            } else {
                for item in checklist.items {
                    let mark = item.isDone ? "[x]" : "[ ]"
                    lines.append("\(mark) \(item.title)")
                }
            }
        }
        return lines.joined(separator: "\n")
    }

    var packingProgress: Double {
        let total = checklists.reduce(0) { $0 + $1.items.count }
        guard total > 0 else { return 0 }
        let done = checklists.reduce(0) { $0 + $1.items.filter(\.isDone).count }
        return Double(done) / Double(total)
    }

    func timelineStage(for destination: Destination) -> TripTimelineStage {
        if destination.visited { return .visited }
        if packingProgress >= 1.0 && !checklists.allSatisfy({ $0.items.isEmpty }) {
            return .ready
        }
        if packingProgress > 0 {
            return .packing
        }
        return .planned
    }

    func toggleFavoritePhrase(_ phrase: String) {
        if let index = favoritePhrases.firstIndex(of: phrase) {
            favoritePhrases.remove(at: index)
        } else {
            favoritePhrases.append(phrase)
            recordActivity()
        }
    }

    func addBudgetEntry(_ entry: BudgetEntry) {
        budgetEntries.insert(entry, at: 0)
        recordActivity()
    }

    func updateBudgetEntry(_ entry: BudgetEntry) {
        guard let index = budgetEntries.firstIndex(where: { $0.id == entry.id }) else { return }
        budgetEntries[index] = entry
        recordActivity()
    }

    func deleteBudgetEntry(_ entry: BudgetEntry) {
        budgetEntries.removeAll { $0.id == entry.id }
        recordActivity()
    }

    var totalBudgetAmount: Double {
        budgetEntries.reduce(0) { $0 + $1.amount }
    }

    func addDayPlanItem(_ item: DayPlanItem) {
        dayPlanItems.insert(item, at: 0)
        recordActivity()
    }

    func updateDayPlanItem(_ item: DayPlanItem) {
        guard let index = dayPlanItems.firstIndex(where: { $0.id == item.id }) else { return }
        dayPlanItems[index] = item
        recordActivity()
    }

    func toggleDayPlanItem(_ item: DayPlanItem) {
        guard let index = dayPlanItems.firstIndex(where: { $0.id == item.id }) else { return }
        dayPlanItems[index].isDone.toggle()
        recordActivity()
    }

    func deleteDayPlanItem(_ item: DayPlanItem) {
        dayPlanItems.removeAll { $0.id == item.id }
        recordActivity()
    }

    func addDocumentItem(title: String, note: String = "") {
        documentItems.append(DocumentItem(title: title, note: note))
        recordActivity()
    }

    func toggleDocumentItem(_ item: DocumentItem) {
        guard let index = documentItems.firstIndex(where: { $0.id == item.id }) else { return }
        documentItems[index].isReady.toggle()
        recordActivity()
    }

    func deleteDocumentItem(_ item: DocumentItem) {
        documentItems.removeAll { $0.id == item.id }
        recordActivity()
    }

    func dismissPackReminderForToday() {
        reminderDismissedDate = Date()
        showPackReminderBanner = false
        HapticFeedback.tap()
    }

    func refreshPackReminder() {
        guard packReminderEnabled else {
            showPackReminderBanner = false
            return
        }

        if let dismissed = reminderDismissedDate, Calendar.current.isDateInToday(dismissed) {
            showPackReminderBanner = false
            return
        }

        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        guard let end = calendar.date(byAdding: .day, value: 7, to: start) else {
            showPackReminderBanner = false
            return
        }

        let upcoming = destinations.contains {
            !$0.visited && $0.date >= start && $0.date <= end
        }

        let incompletePacking = checklists.allSatisfy({ $0.items.isEmpty }) || packingProgress < 1.0
        showPackReminderBanner = upcoming && incompletePacking
    }

    func recordActivity() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        if let last = lastActivityDate {
            let lastDay = calendar.startOfDay(for: last)
            let diff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
            if diff == 1 {
                streakDays += 1
            } else if diff > 1 {
                streakDays = 1
            }
        } else {
            streakDays = max(streakDays, 1)
        }

        lastActivityDate = Date()
        evaluateAchievements()
    }

    func tickSessionMinuteIfNeeded() {
        totalMinutesUsed += 1
    }

    func evaluateAchievements() {
        var newlyUnlocked: [String] = []

        func unlock(_ id: String, condition: Bool) {
            guard condition, achievementsUnlocked[id] == nil else { return }
            achievementsUnlocked[id] = Date()
            newlyUnlocked.append(id)
        }

        unlock("first_destination", condition: destinationsAdded >= 1)
        unlock("globetrotter", condition: destinationsAdded >= 10)
        unlock("master_packer", condition: checklistsCompleted >= 5)
        unlock("frequent_traveler", condition: tripsCompleted >= 20)
        unlock("power_user", condition: destinationsAdded >= 50)
        unlock("active_user", condition: tripsCompleted >= 10)
        unlock("dedicated_user", condition: tripsCompleted >= 50)
        unlock("three_day_streak", condition: streakDays >= 3)

        if !newlyUnlocked.isEmpty {
            pendingAchievementIds.append(contentsOf: newlyUnlocked)
            NotificationCenter.default.post(
                name: .achievementUnlocked,
                object: nil,
                userInfo: ["ids": newlyUnlocked]
            )
        }
    }

    func consumeNextAchievementBanner() -> String? {
        guard !pendingAchievementIds.isEmpty else { return nil }
        return pendingAchievementIds.removeFirst()
    }

    func resetAllData() {
        let domain = Bundle.main.bundleIdentifier ?? ""
        defaults.removePersistentDomain(forName: domain)
        defaults.synchronize()

        hasSeenOnboarding = false
        totalSessionsCompleted = 0
        totalMinutesUsed = 0
        streakDays = 0
        lastActivityDate = nil
        achievementsUnlocked = [:]
        destinations = []
        destinationsAdded = 0
        checklists = Self.defaultChecklists()
        checklistsCompleted = 0
        tripsCompleted = 0
        lastEditedDate = nil
        favoritePhrases = []
        budgetEntries = []
        dayPlanItems = []
        documentItems = Self.defaultDocuments()
        packReminderEnabled = true
        reminderDismissedDate = nil
        pendingAchievementIds = []
        showPackReminderBanner = false

        NotificationCenter.default.post(name: .dataReset, object: nil)
    }

    var unlockedAchievementCount: Int {
        achievementsUnlocked.count
    }

    private func saveCodable<T: Codable>(_ value: T, key: String) {
        Self.saveCodable(value, key: key, defaults: defaults, encoder: encoder)
    }

    private static func saveCodable<T: Codable>(
        _ value: T,
        key: String,
        defaults: UserDefaults,
        encoder: JSONEncoder = JSONEncoder()
    ) {
        guard let data = try? encoder.encode(value) else { return }
        defaults.set(data, forKey: key)
    }

    private static func loadCodable<T: Codable>(
        key: String,
        defaults: UserDefaults,
        decoder: JSONDecoder = JSONDecoder()
    ) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? decoder.decode(T.self, from: data)
    }

    private static func defaultChecklists() -> [Checklist] {
        [
            Checklist(title: "Clothing"),
            Checklist(title: "Toiletries"),
            Checklist(title: "Essentials")
        ]
    }

    private static func defaultDocuments() -> [DocumentItem] {
        [
            DocumentItem(title: "Passport"),
            DocumentItem(title: "Visa"),
            DocumentItem(title: "Tickets"),
            DocumentItem(title: "Insurance"),
            DocumentItem(title: "Booking confirmation")
        ]
    }
}
