import SwiftUI

struct Feature2View: View {
    @EnvironmentObject private var store: AppDataStore
    @StateObject private var viewModel = Feature2ViewModel()
    @State private var editMode: EditMode = .inactive
    @State private var showTemplates = false
    @State private var showShare = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                VStack(spacing: 0) {
                    BannerImageView(name: "banner_packing", height: 110)
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    if store.checklists.allSatisfy({ $0.items.isEmpty }) {
                        EmptyStateView(
                            symbol: "suitcase.fill",
                            message: "Start packing now!"
                        )
                    } else {
                        List {
                            ForEach(store.checklists) { checklist in
                                Section {
                                    ForEach(checklist.items) { item in
                                        ChecklistItemRow(
                                            item: item,
                                            isPulsing: viewModel.pulsingItemId == item.id
                                        ) {
                                            viewModel.toggleItem(
                                                store: store,
                                                categoryId: checklist.id,
                                                itemId: item.id
                                            )
                                        }
                                        .listRowBackground(Color("AppSurface").opacity(0.55))
                                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                            Button(role: .destructive) {
                                                HapticFeedback.tap()
                                                store.deleteChecklistItem(
                                                    categoryId: checklist.id,
                                                    itemId: item.id
                                                )
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                    }
                                    .onMove { source, destination in
                                        store.moveChecklistItem(
                                            categoryId: checklist.id,
                                            from: source,
                                            to: destination
                                        )
                                    }
                                } header: {
                                    HStack {
                                        Text(checklist.title)
                                            .foregroundStyle(Color("AppPrimary"))
                                        if checklist.completed {
                                            Image(systemName: "checkmark.seal.fill")
                                                .foregroundStyle(Color("AppAccent"))
                                        }
                                        Spacer()
                                        Button {
                                            HapticFeedback.tap()
                                            viewModel.openAddItem(categoryId: checklist.id)
                                        } label: {
                                            Image(systemName: "plus.circle.fill")
                                                .foregroundStyle(Color("AppPrimary"))
                                                .frame(width: 44, height: 44)
                                        }
                                    }
                                }
                            }
                        }
                        .listStyle(.insetGrouped)
                        .scrollContentBackground(.hidden)
                        .environment(\.editMode, $editMode)
                    }
                }

                SuccessCheckOverlay(isVisible: $viewModel.showSuccess)
            }
            .navigationTitle("Packing & Itinerary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(editMode == .active ? "Done" : "Reorder") {
                        HapticFeedback.tap()
                        withAnimation(.easeInOut(duration: 0.25)) {
                            editMode = editMode == .active ? .inactive : .active
                        }
                    }
                    .foregroundStyle(Color("AppPrimary"))
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Add Item") {
                            HapticFeedback.tap()
                            viewModel.openAddItem(categoryId: store.checklists.first?.id)
                        }
                        Button("Add Category") {
                            HapticFeedback.tap()
                            viewModel.openAddCategory()
                        }
                        Button("Smart Templates") {
                            HapticFeedback.tap()
                            showTemplates = true
                        }
                        Button("Share Packing List") {
                            HapticFeedback.tap()
                            showShare = true
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundStyle(Color("AppPrimary"))
                            .frame(width: 44, height: 44)
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    HapticFeedback.tap()
                    viewModel.openAddItem(categoryId: store.checklists.first?.id)
                } label: {
                    Text("Add Item")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color("AppBackground"))
            }
            .sheet(isPresented: $viewModel.showAddItem) {
                AddTextSheet(
                    title: "Add Item",
                    placeholder: "Item name",
                    text: $viewModel.newTitle,
                    error: viewModel.titleError,
                    shakeTrigger: viewModel.shakeTrigger
                ) {
                    viewModel.saveItem(into: store)
                }
            }
            .sheet(isPresented: $viewModel.showAddCategory) {
                AddTextSheet(
                    title: "Add Category",
                    placeholder: "Category name",
                    text: $viewModel.newTitle,
                    error: viewModel.titleError,
                    shakeTrigger: viewModel.shakeTrigger
                ) {
                    viewModel.saveCategory(into: store)
                }
            }
            .sheet(isPresented: $showTemplates) {
                PackingTemplatesSheet { template in
                    store.applyPackingTemplate(template)
                    HapticFeedback.saveComplete()
                    viewModel.showSuccess = true
                    showTemplates = false
                }
            }
            .sheet(isPresented: $showShare) {
                ShareSheet(items: [store.packingListShareText()])
            }
        }
        .screenRoot()
        .dismissKeyboardOnTap()
    }
}

private struct ChecklistItemRow: View {
    let item: ChecklistItem
    let isPulsing: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.isDone ? Color("AppAccent") : Color("AppTextSecondary"))
                    .frame(width: 44, height: 44)

                Text(item.title)
                    .font(.body)
                    .foregroundStyle(Color("AppTextPrimary"))
                    .strikethrough(item.isDone, color: Color("AppTextSecondary"))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)

                Spacer()
            }
            .padding(.vertical, 2)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isPulsing ? Color("AppAccent").opacity(0.25) : Color.clear)
            )
            .animation(.easeInOut(duration: 0.4), value: isPulsing)
        }
        .buttonStyle(.plain)
    }
}

private struct AddTextSheet: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let error: String
    let shakeTrigger: CGFloat
    let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(placeholder, text: $text)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .modifier(ShakeEffect(animatableData: shakeTrigger))

                    if !error.isEmpty {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(Color.red)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
            .scrollDismissesKeyboard(.interactively)
            .dismissKeyboardOnTap()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        HapticFeedback.tap()
                        dismiss()
                    }
                    .foregroundStyle(Color("AppTextSecondary"))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave()
                    }
                    .foregroundStyle(Color("AppPrimary"))
                }
            }
            .toolbarBackground(Color("AppSurface"), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .presentationDetents([.medium])
    }
}
