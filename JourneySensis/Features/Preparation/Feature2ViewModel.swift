import Foundation
import Combine

final class Feature2ViewModel: ObservableObject {
    @Published var showAddItem = false
    @Published var showAddCategory = false
    @Published var selectedCategoryId: UUID?
    @Published var newTitle = ""
    @Published var titleError = ""
    @Published var shakeTrigger: CGFloat = 0
    @Published var showSuccess = false
    @Published var pulsingItemId: UUID?

    func openAddItem(categoryId: UUID?) {
        selectedCategoryId = categoryId
        newTitle = ""
        titleError = ""
        showAddItem = true
    }

    func openAddCategory() {
        newTitle = ""
        titleError = ""
        showAddCategory = true
    }

    func saveItem(into store: AppDataStore) {
        let trimmed = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            titleError = "Please enter an item name."
            HapticFeedback.warning()
            shakeTrigger += 1
            return
        }

        let categoryId = selectedCategoryId ?? store.checklists.first?.id
        guard let categoryId else {
            titleError = "Add a category first."
            HapticFeedback.warning()
            return
        }

        store.addChecklistItem(categoryId: categoryId, title: trimmed)
        HapticFeedback.saveComplete()
        showSuccess = true
        showAddItem = false
    }

    func saveCategory(into store: AppDataStore) {
        let trimmed = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            titleError = "Please enter a category name."
            HapticFeedback.warning()
            shakeTrigger += 1
            return
        }

        store.addChecklistCategory(title: trimmed)
        HapticFeedback.saveComplete()
        showSuccess = true
        showAddCategory = false
    }

    func toggleItem(store: AppDataStore, categoryId: UUID, itemId: UUID) {
        store.toggleChecklistItem(categoryId: categoryId, itemId: itemId)
        HapticFeedback.saveComplete()
        pulsingItemId = itemId
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            if self.pulsingItemId == itemId {
                self.pulsingItemId = nil
            }
        }
        showSuccess = true
    }
}
