import SwiftUI

struct DayPlanView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showAdd = false
    @State private var title = ""
    @State private var note = ""
    @State private var date = Date()
    @State private var slot: DaySlot = .morning
    @State private var destinationName = ""
    @State private var titleError = ""
    @State private var shake: CGFloat = 0

    private var grouped: [(DaySlot, [DayPlanItem])] {
        DaySlot.allCases.map { slot in
            (slot, store.dayPlanItems.filter { $0.slot == slot }.sorted { $0.date < $1.date })
        }
    }

    var body: some View {
        ZStack {
            AppBackgroundView()

            if store.dayPlanItems.isEmpty {
                EmptyStateView(
                    symbol: "sun.horizon.fill",
                    message: "Plan your day in morning, afternoon, and evening blocks."
                )
            } else {
                List {
                    ForEach(grouped, id: \.0) { slot, items in
                        if !items.isEmpty {
                            Section(slot.title) {
                                ForEach(items) { item in
                                    Button {
                                        HapticFeedback.tap()
                                        store.toggleDayPlanItem(item)
                                    } label: {
                                        HStack(spacing: 12) {
                                            Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                                                .foregroundStyle(item.isDone ? Color("AppAccent") : Color("AppTextSecondary"))
                                                .frame(width: 44, height: 44)

                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(item.title)
                                                    .font(.body)
                                                    .foregroundStyle(Color("AppTextPrimary"))
                                                    .strikethrough(item.isDone)
                                                if !item.note.isEmpty {
                                                    Text(item.note)
                                                        .font(.caption)
                                                        .foregroundStyle(Color("AppTextSecondary"))
                                                }
                                                if !item.destinationName.isEmpty {
                                                    Text(item.destinationName)
                                                        .font(.caption2)
                                                        .foregroundStyle(Color("AppPrimary"))
                                                }
                                            }
                                            Spacer()
                                        }
                                    }
                                    .listRowBackground(Color("AppSurface").opacity(0.55))
                                    .swipeActions {
                                        Button(role: .destructive) {
                                            HapticFeedback.tap()
                                            store.deleteDayPlanItem(item)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("Day Plan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color("AppBackground"), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    HapticFeedback.tap()
                    title = ""
                    note = ""
                    date = Date()
                    slot = .morning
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
                        TextField("Activity", text: $title)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .modifier(ShakeEffect(animatableData: shake))
                        if !titleError.isEmpty {
                            Text(titleError).font(.caption).foregroundStyle(Color.red)
                        }
                        TextField("Note", text: $note, axis: .vertical)
                            .lineLimit(2...4)
                            .foregroundStyle(Color("AppTextPrimary"))
                        TextField("Destination (optional)", text: $destinationName)
                            .foregroundStyle(Color("AppTextPrimary"))
                        Picker("Time of day", selection: $slot) {
                            ForEach(DaySlot.allCases) { item in
                                Text(item.title).tag(item)
                            }
                        }
                        DatePicker("Date", selection: $date, displayedComponents: .date)
                            .tint(Color("AppPrimary"))
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color("AppBackground"))
                .scrollDismissesKeyboard(.interactively)
                .dismissKeyboardOnTap()
                .navigationTitle("Add Plan Item")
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
                                titleError = "Please enter an activity."
                                HapticFeedback.warning()
                                shake += 1
                                return
                            }
                            store.addDayPlanItem(
                                DayPlanItem(
                                    title: trimmed,
                                    note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                                    date: date,
                                    slot: slot,
                                    destinationName: destinationName.trimmingCharacters(in: .whitespacesAndNewlines)
                                )
                            )
                            HapticFeedback.saveComplete()
                            showAdd = false
                        }
                        .foregroundStyle(Color("AppPrimary"))
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
    }
}
