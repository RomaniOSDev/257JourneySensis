import Foundation
import Combine

final class Feature1ViewModel: ObservableObject {
    @Published var showAddSheet = false
    @Published var editingDestination: Destination?
    @Published var showSuccess = false

    @Published var name = ""
    @Published var country = ""
    @Published var note = ""
    @Published var date = Date()
    @Published var nameError = ""
    @Published var shakeTrigger: CGFloat = 0

    func prepareAdd() {
        name = ""
        country = ""
        note = ""
        date = Date()
        nameError = ""
        editingDestination = nil
        showAddSheet = true
    }

    func prepareEdit(_ destination: Destination) {
        editingDestination = destination
        name = destination.name
        country = destination.country
        note = destination.note
        date = destination.date
        nameError = ""
        showAddSheet = true
    }

    func save(into store: AppDataStore) -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCountry = country.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else {
            nameError = "Please enter a destination name."
            HapticFeedback.warning()
            shakeTrigger += 1
            return false
        }

        if var existing = editingDestination {
            existing.name = trimmedName
            existing.country = trimmedCountry
            existing.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
            existing.date = date
            store.updateDestination(existing)
        } else {
            let destination = Destination(
                name: trimmedName,
                country: trimmedCountry,
                note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                date: date
            )
            store.addDestination(destination)
        }

        HapticFeedback.saveComplete()
        HapticFeedback.success()
        showSuccess = true
        showAddSheet = false
        return true
    }
}
