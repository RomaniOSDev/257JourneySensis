import SwiftUI

struct Feature3View: View {
    @EnvironmentObject private var store: AppDataStore
    @StateObject private var viewModel = Feature3ViewModel()

    private var languages: [String] {
        Array(Set(ReferenceCatalog.phrases.map(\.language))).sorted()
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        BannerImageView(name: "banner_reference", height: 110)
                            .padding(.horizontal, 16)
                            .padding(.top, 8)

                        if store.favoritePhrases.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "globe.asia.australia")
                                    .font(.system(size: 40))
                                    .foregroundStyle(Color("AppPrimary"))
                                Text("Discover and save useful phrases here!")
                                    .font(.subheadline)
                                    .foregroundStyle(Color("AppTextSecondary"))
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 16)
                        } else {
                            sectionTitle("Favorites")
                            ForEach(store.favoritePhrases, id: \.self) { id in
                                if let phrase = ReferenceCatalog.phrases.first(where: { $0.id == id }) {
                                    phraseCard(phrase)
                                        .padding(.horizontal, 16)
                                        .contextMenu {
                                            Button {
                                                viewModel.addPhraseFavorite(phrase.id, store: store)
                                            } label: {
                                                Label("Remove Favorite", systemImage: "star.slash")
                                            }
                                        }
                                }
                            }
                        }

                        sectionTitle("Common Phrases")

                        ForEach(languages, id: \.self) { language in
                            languageBlock(language)
                                .padding(.horizontal, 16)
                        }

                        Color.clear.frame(height: 24)
                    }
                    .frame(maxWidth: .infinity)
                }
                .scrollDismissesKeyboard(.interactively)

                SuccessCheckOverlay(isVisible: $viewModel.showSuccess)
            }
            .navigationTitle("Travel Phrases")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .screenRoot()
        .dismissKeyboardOnTap()
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.headline)
            .foregroundStyle(Color("AppPrimary"))
            .padding(.horizontal, 16)
            .padding(.top, 4)
    }

    private func languageBlock(_ language: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                HapticFeedback.tap()
                withAnimation(.easeInOut(duration: 0.25)) {
                    if viewModel.expandedLanguages.contains(language) {
                        viewModel.expandedLanguages.remove(language)
                    } else {
                        viewModel.expandedLanguages.insert(language)
                    }
                }
            } label: {
                HStack {
                    Text(language)
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                    Spacer()
                    Image(systemName: viewModel.expandedLanguages.contains(language) ? "chevron.up" : "chevron.down")
                        .foregroundStyle(Color("AppTextSecondary"))
                }
                .padding(14)
                .frame(minHeight: 44)
            }
            .buttonStyle(.plain)

            if viewModel.expandedLanguages.contains(language) {
                ForEach(ReferenceCatalog.phrases.filter { $0.language == language }) { phrase in
                    phraseCard(phrase)
                        .contextMenu {
                            Button {
                                viewModel.addPhraseFavorite(phrase.id, store: store)
                            } label: {
                                Label(
                                    store.favoritePhrases.contains(phrase.id)
                                    ? "Remove Favorite"
                                    : "Add to Favorites",
                                    systemImage: "star"
                                )
                            }
                        }
                        .onTapGesture {
                            viewModel.addPhraseFavorite(phrase.id, store: store)
                        }
                }
            }
        }
        .surfaceCard()
    }

    private func phraseCard(_ phrase: TravelPhrase) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(phrase.phrase)
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(phrase.translation)
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            Spacer()
            if store.favoritePhrases.contains(phrase.id) {
                Image(systemName: "star.fill")
                    .foregroundStyle(Color("AppAccent"))
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color("AppBackground").opacity(0.35))
        )
    }
}
