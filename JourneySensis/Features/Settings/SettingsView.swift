import StoreKit
import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                ScrollView {
                    VStack(spacing: 16) {
                        Toggle(isOn: Binding(
                            get: { store.packReminderEnabled },
                            set: { newValue in
                                HapticFeedback.tap()
                                store.packReminderEnabled = newValue
                                store.refreshPackReminder()
                            }
                        )) {
                            HStack(spacing: 12) {
                                Image(systemName: "bell.fill")
                                    .foregroundStyle(Color("AppPrimary"))
                                    .frame(width: 28)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Pack Reminders")
                                        .foregroundStyle(Color("AppTextPrimary"))
                                    Text("In-app banner before upcoming trips")
                                        .font(.caption)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                            }
                        }
                        .tint(Color("AppPrimary"))
                        .padding(16)
                        .surfaceCard()
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                        VStack(spacing: 0) {
                            settingsRow(title: "Rate Us", symbol: "star.fill") {
                                HapticFeedback.tap()
                                rateApp()
                            }

                            divider

                            settingsRow(title: "Privacy Policy", symbol: "hand.raised.fill") {
                                HapticFeedback.tap()
                                openLink(.privacyPolicy)
                            }

                            divider

                            settingsRow(title: "Terms of Use", symbol: "doc.text.fill") {
                                HapticFeedback.tap()
                                openLink(.termsOfUse)
                            }
                        }
                        .surfaceCard()
                        .padding(.horizontal, 16)

                        Button {
                            HapticFeedback.warning()
                            showResetAlert = true
                        } label: {
                            HStack {
                                Image(systemName: "trash.fill")
                                Text("Reset All Data")
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                Spacer()
                            }
                            .foregroundStyle(Color.red)
                            .padding(16)
                            .frame(minHeight: 44)
                        }
                        .surfaceCard()
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    }
                    .frame(maxWidth: .infinity)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .alert("Reset All Data", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) {
                    HapticFeedback.tap()
                }
                Button("Reset", role: .destructive) {
                    HapticFeedback.warning()
                    store.resetAllData()
                }
            } message: {
                Text("This will clear all destinations, checklists, favorites, and achievements on this device.")
            }
        }
        .screenRoot()
        .dismissKeyboardOnTap()
    }

    private var divider: some View {
        Rectangle()
            .fill(Color("AppTextSecondary").opacity(0.2))
            .frame(height: 1)
            .padding(.leading, 52)
    }

    private func settingsRow(title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .foregroundStyle(Color("AppPrimary"))
                    .frame(width: 28)

                Text(title)
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(minHeight: 44)
        }
        .buttonStyle(.plain)
    }

    private func openLink(_ link: AppLinks) {
        if let url = link.url {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}
