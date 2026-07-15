import SwiftUI

struct BudgetNotesView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showAdd = false
    @State private var title = ""
    @State private var amountText = ""
    @State private var note = ""
    @State private var destinationName = ""
    @State private var titleError = ""
    @State private var shake: CGFloat = 0

    private var amountFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        return formatter
    }

    var body: some View {
        ZStack {
            AppBackgroundView()

            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Total Notes")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                        Text(formatted(store.totalBudgetAmount))
                            .font(.title2.bold())
                            .foregroundStyle(Color("AppPrimary"))
                    }
                    Spacer()
                }
                .padding(16)
                .surfaceCard()
                .padding(.horizontal, 16)
                .padding(.top, 8)

                if store.budgetEntries.isEmpty {
                    EmptyStateView(
                        symbol: "note.text",
                        message: "Add spending notes for your trips. Everything stays on this device."
                    )
                } else {
                    List {
                        ForEach(store.budgetEntries) { entry in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(entry.title)
                                        .font(.headline)
                                        .foregroundStyle(Color("AppTextPrimary"))
                                    Spacer()
                                    Text(formatted(entry.amount))
                                        .font(.subheadline.bold())
                                        .foregroundStyle(Color("AppPrimary"))
                                }
                                if !entry.destinationName.isEmpty {
                                    Text(entry.destinationName)
                                        .font(.caption)
                                        .foregroundStyle(Color("AppAccent"))
                                }
                                if !entry.note.isEmpty {
                                    Text(entry.note)
                                        .font(.caption)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                            }
                            .padding(.vertical, 4)
                            .listRowBackground(Color("AppSurface").opacity(0.55))
                            .swipeActions {
                                Button(role: .destructive) {
                                    HapticFeedback.tap()
                                    store.deleteBudgetEntry(entry)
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
        .navigationTitle("Budget Notes")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color("AppBackground"), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    HapticFeedback.tap()
                    title = ""
                    amountText = ""
                    note = ""
                    destinationName = ""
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
                        TextField("Title", text: $title)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .modifier(ShakeEffect(animatableData: shake))
                        if !titleError.isEmpty {
                            Text(titleError).font(.caption).foregroundStyle(Color.red)
                        }
                        TextField("Amount", text: $amountText)
                            .keyboardType(.decimalPad)
                            .foregroundStyle(Color("AppTextPrimary"))
                        TextField("Destination (optional)", text: $destinationName)
                            .foregroundStyle(Color("AppTextPrimary"))
                        TextField("Note", text: $note, axis: .vertical)
                            .lineLimit(2...4)
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color("AppBackground"))
                .scrollDismissesKeyboard(.interactively)
                .dismissKeyboardOnTap()
                .navigationTitle("Add Budget Note")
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
                        Button("Save") { save() }
                            .foregroundStyle(Color("AppPrimary"))
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
    }

    private func formatted(_ value: Double) -> String {
        amountFormatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
    }

    private func save() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            titleError = "Please enter a title."
            HapticFeedback.warning()
            shake += 1
            return
        }
        let normalized = amountText.replacingOccurrences(of: ",", with: ".")
        let amount = Double(normalized) ?? 0
        store.addBudgetEntry(
            BudgetEntry(
                title: trimmed,
                amount: amount,
                note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                destinationName: destinationName.trimmingCharacters(in: .whitespacesAndNewlines)
            )
        )
        HapticFeedback.saveComplete()
        showAdd = false
    }
}
