import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var page = 0

    private let pages: [(symbol: String, headline: String, detail: String)] = [
        ("map.fill", "Plan Your Trips", "Discover how this app helps you efficiently plan your journeys."),
        ("checklist", "Organize Essentials", "Create and manage packing checklists to ensure all necessities are included."),
        ("airplane.departure", "Start Exploring", "Add your first destination to kick off your travel planning journey.")
    ]

    var body: some View {
        ZStack {
            AppBackgroundView()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPage(
                            symbol: pages[index].symbol,
                            headline: pages[index].headline,
                            detail: pages[index].detail,
                            isActive: page == index
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: page)

                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Capsule()
                            .fill(index == page ? Color("AppPrimary") : Color("AppTextSecondary").opacity(0.4))
                            .frame(width: index == page ? 22 : 8, height: 8)
                            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: page)
                    }
                }
                .padding(.bottom, 20)

                Button {
                    HapticFeedback.tap()
                    if page < pages.count - 1 {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            page += 1
                        }
                    } else {
                        HapticFeedback.saveComplete()
                        store.completeOnboarding()
                    }
                } label: {
                    Text(page < pages.count - 1 ? "Next" : "Get Started")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 24)
                .padding(.bottom, 36)
            }
        }
        .screenRoot()
    }
}

private struct OnboardingPage: View {
    let symbol: String
    let headline: String
    let detail: String
    let isActive: Bool

    @State private var appeared = false

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color("AppPrimary").opacity(0.35),
                                Color("AppPrimary").opacity(0.05),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: 110
                        )
                    )
                    .frame(width: 220, height: 220)

                Image(systemName: symbol)
                    .font(.system(size: 72, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color("AppPrimary"), Color("AppAccent")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color("AppPrimary").opacity(0.45), radius: 16, x: 0, y: 8)
            }
            .scaleEffect(appeared ? 1 : 0.7)
            .opacity(appeared ? 1 : 0)

            VStack(spacing: 12) {
                Text(headline)
                    .font(.title.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
                    .multilineTextAlignment(.center)

                Text(detail)
                    .font(.body)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }
            .opacity(appeared ? 1 : 0)

            Spacer()
            Spacer()
        }
        .onChange(of: isActive) { active in
            if active {
                appeared = false
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    appeared = true
                }
            }
        }
        .onAppear {
            if isActive {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    appeared = true
                }
            }
        }
    }
}
