import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var selectedTab = 0
    @State private var bannerTitle: String?
    @State private var bannerVisible = false
    @Environment(\.scenePhase) private var scenePhase
    @State private var minuteTimer: Timer?

    private let tabs: [(title: String, icon: String)] = [
        ("Wishboard", "mappin.and.ellipse"),
        ("Prepare", "suitcase.fill"),
        ("Stats", "chart.bar.fill"),
        ("Settings", "gearshape.fill")
    ]

    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ZStack(alignment: .top) {
                    Group {
                        switch selectedTab {
                        case 0:
                            Feature1View()
                        case 1:
                            ToolsHubView()
                        case 2:
                            StatsView()
                        default:
                            SettingsView()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()

                    VStack(spacing: 8) {
                        if store.showPackReminderBanner {
                            PackReminderBanner(
                                onDismiss: {
                                    store.dismissPackReminderForToday()
                                },
                                onOpenPacking: {
                                    HapticFeedback.tap()
                                    store.dismissPackReminderForToday()
                                    selectedTab = 1
                                }
                            )
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }

                        if bannerVisible, let bannerTitle {
                            AchievementBannerView(title: bannerTitle)
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }
                    }
                    .padding(.top, 8)
                    .zIndex(10)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                customTabBar
            }
        }
        .dismissKeyboardOnTap()
        .onReceive(NotificationCenter.default.publisher(for: .achievementUnlocked)) { _ in
            presentNextBannerIfNeeded()
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                startMinuteTimer()
                store.recordActivity()
            } else {
                stopMinuteTimer()
            }
        }
        .onAppear {
            startMinuteTimer()
            store.refreshPackReminder()
        }
        .onDisappear {
            stopMinuteTimer()
        }
    }

    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { index in
                Button {
                    HapticFeedback.tap()
                    withAnimation(.easeInOut(duration: 0.25)) {
                        selectedTab = index
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tabs[index].icon)
                            .font(.system(size: 18, weight: .semibold))
                        Text(tabs[index].title)
                            .font(.caption2)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(selectedTab == index ? Color("AppBackground") : Color("AppTextSecondary"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        Group {
                            if selectedTab == index {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color("AppPrimary"), Color("AppAccent")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .shadow(color: Color("AppPrimary").opacity(0.35), radius: 6, x: 0, y: 3)
                            }
                        }
                    )
                }
                .buttonStyle(TabPressStyle())
            }
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color.black.opacity(0.4), radius: 14, x: 0, y: -2)
        )
        .padding(.horizontal, 12)
        .padding(.top, 6)
        .padding(.bottom, 6)
        .background(Color("AppBackground"))
    }

    private func presentNextBannerIfNeeded() {
        guard !bannerVisible else { return }
        guard let id = store.consumeNextAchievementBanner(),
              let achievement = AchievementCatalog.all.first(where: { $0.id == id }) else { return }

        HapticFeedback.achievementUnlocked()
        bannerTitle = achievement.title
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            bannerVisible = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeInOut(duration: 0.3)) {
                bannerVisible = false
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                presentNextBannerIfNeeded()
            }
        }
    }

    private func startMinuteTimer() {
        stopMinuteTimer()
        minuteTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
            DispatchQueue.main.async {
                store.tickSessionMinuteIfNeeded()
            }
        }
    }

    private func stopMinuteTimer() {
        minuteTimer?.invalidate()
        minuteTimer = nil
    }
}

private struct TabPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

private struct PackReminderBanner: View {
    let onDismiss: () -> Void
    let onOpenPacking: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "bell.fill")
                .foregroundStyle(Color("AppPrimary"))

            VStack(alignment: .leading, spacing: 2) {
                Text("Pack tonight")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text("You have a trip coming up. Finish your packing list.")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .lineLimit(2)
            }

            Spacer(minLength: 0)

            Button("Pack", action: onOpenPacking)
                .font(.caption.weight(.bold))
                .foregroundStyle(Color("AppBackground"))
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color("AppPrimary")))

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color("AppTextSecondary"))
                    .frame(width: 32, height: 32)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color.black.opacity(0.35), radius: 10, y: 4)
        )
        .padding(.horizontal, 16)
    }
}
