import SwiftUI

struct Feature1View: View {
    @EnvironmentObject private var store: AppDataStore
    @StateObject private var viewModel = Feature1ViewModel()

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                VStack(spacing: 0) {
                    BannerImageView(name: "banner_wishboard", height: 110)
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    if store.destinations.isEmpty {
                        EmptyStateView(
                            symbol: "mappin.and.ellipse",
                            message: "No trips yet, add your dream destinations!"
                        )
                    } else {
                        List {
                            ForEach(store.destinations) { destination in
                                Button {
                                    HapticFeedback.tap()
                                    viewModel.prepareEdit(destination)
                                } label: {
                                    DestinationCard(
                                        destination: destination,
                                        dateText: dateFormatter.string(from: destination.date)
                                    )
                                }
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        HapticFeedback.tap()
                                        store.deleteDestination(destination)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }

                                    if !destination.visited {
                                        Button {
                                            HapticFeedback.saveComplete()
                                            store.markVisited(destination)
                                            viewModel.showSuccess = true
                                        } label: {
                                            Label("Visited", systemImage: "checkmark.circle")
                                        }
                                        .tint(Color("AppPrimary"))
                                    }
                                }
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }
                }

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            HapticFeedback.tap()
                            viewModel.prepareAdd()
                        } label: {
                            Image(systemName: "plus")
                                .font(.title2.weight(.bold))
                                .foregroundStyle(Color("AppBackground"))
                                .frame(width: 56, height: 56)
                                .background(
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color("AppPrimary"), Color("AppAccent")],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .shadow(color: Color("AppPrimary").opacity(0.45), radius: 10, x: 0, y: 5)
                                )
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
                    }
                }

                SuccessCheckOverlay(isVisible: $viewModel.showSuccess)
            }
            .navigationTitle("Wishboard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $viewModel.showAddSheet) {
                DestinationFormSheet(viewModel: viewModel)
                    .environmentObject(store)
            }
        }
        .screenRoot()
        .dismissKeyboardOnTap()
    }
}

private struct DestinationCard: View {
    let destination: Destination
    let dateText: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(destination.name)
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(1)
                Spacer()
                if destination.visited {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(Color("AppAccent"))
                }
            }

            Text(destination.country.isEmpty ? "Country not set" : destination.country)
                .font(.subheadline)
                .foregroundStyle(Color("AppTextSecondary"))

            if !destination.note.isEmpty {
                Text(destination.note)
                    .font(.footnote)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .lineLimit(2)
            }

            Text(dateText)
                .font(.caption)
                .foregroundStyle(Color("AppPrimary"))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}

private struct DestinationFormSheet: View {
    @EnvironmentObject private var store: AppDataStore
    @ObservedObject var viewModel: Feature1ViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Destination name", text: $viewModel.name)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .modifier(ShakeEffect(animatableData: viewModel.shakeTrigger))

                    if !viewModel.nameError.isEmpty {
                        Text(viewModel.nameError)
                            .font(.caption)
                            .foregroundStyle(Color.red)
                    }

                    TextField("Country", text: $viewModel.country)
                        .foregroundStyle(Color("AppTextPrimary"))

                    TextField("Visit note", text: $viewModel.note, axis: .vertical)
                        .lineLimit(3...6)
                        .foregroundStyle(Color("AppTextPrimary"))

                    DatePicker("Planned date", selection: $viewModel.date, displayedComponents: .date)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .tint(Color("AppPrimary"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
            .scrollDismissesKeyboard(.interactively)
            .dismissKeyboardOnTap()
            .navigationTitle(viewModel.editingDestination == nil ? "Add Destination" : "Edit Destination")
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
                        _ = viewModel.save(into: store)
                    }
                    .foregroundStyle(Color("AppPrimary"))
                }
            }
            .toolbarBackground(Color("AppSurface"), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .presentationDetents([.medium, .large])
    }
}
