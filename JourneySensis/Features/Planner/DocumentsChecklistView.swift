import SwiftUI

struct DocumentsChecklistView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showAdd = false
    @State private var title = ""
    @State private var note = ""
    @State private var titleError = ""
    @State private var shake: CGFloat = 0

    private var readyCount: Int {
        store.documentItems.filter(\.isReady).count
    }

    var body: some View {
        ZStack {
            AppBackgroundView()

            VStack(spacing: 0) {
                HStack {
                    Text("Ready \(readyCount)/\(store.documentItems.count)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color("AppPrimary"))
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 4)

                if store.documentItems.isEmpty {
                    EmptyStateView(
                        symbol: "doc.text.fill",
                        message: "Add travel documents to track before departure."
                    )
                } else {
                    List {
                        ForEach(store.documentItems) { item in
                            Button {
                                HapticFeedback.saveComplete()
                                store.toggleDocumentItem(item)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: item.isReady ? "checkmark.seal.fill" : "seal")
                                        .foregroundStyle(item.isReady ? Color("AppAccent") : Color("AppTextSecondary"))
                                        .frame(width: 44, height: 44)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.title)
                                            .font(.body)
                                            .foregroundStyle(Color("AppTextPrimary"))
                                        if !item.note.isEmpty {
                                            Text(item.note)
                                                .font(.caption)
                                                .foregroundStyle(Color("AppTextSecondary"))
                                        }
                                    }
                                    Spacer()
                                }
                            }
                            .listRowBackground(Color("AppSurface").opacity(0.55))
                            .swipeActions {
                                Button(role: .destructive) {
                                    HapticFeedback.tap()
                                    store.deleteDocumentItem(item)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .navigationTitle("Travel Documents")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color("AppBackground"), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    HapticFeedback.tap()
                    title = ""
                    note = ""
                    titleError = ""
                    showAdd = true
                } label: {
                    Image(systemName: "plus")
                        .foregroundStyle(Color("AppPrimary"))
                        .frame(width: 44, height: 44)
                }
            }
        }
        .sheet(isPresented: $showAdd) {
            NavigationStack {
                Form {
                    Section {
                        TextField("Document name", text: $title)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .modifier(ShakeEffect(animatableData: shake))
                        if !titleError.isEmpty {
                            Text(titleError).font(.caption).foregroundStyle(Color.red)
                        }
                        TextField("Note", text: $note, axis: .vertical)
                            .lineLimit(2...4)
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color("AppBackground"))
                .scrollDismissesKeyboard(.interactively)
                .dismissKeyboardOnTap()
                .navigationTitle("Add Document")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            HapticFeedback.tap()
                            showAdd = false
                        }
                        .foregroundStyle(Color("AppTextSecondary"))
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmed.isEmpty else {
                                titleError = "Please enter a document name."
                                HapticFeedback.warning()
                                shake += 1
                                return
                            }
                            store.addDocumentItem(
                                title: trimmed,
                                note: note.trimmingCharacters(in: .whitespacesAndNewlines)
                            )
                            HapticFeedback.saveComplete()
                            showAdd = false
                        }
                        .foregroundStyle(Color("AppPrimary"))
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }
}
