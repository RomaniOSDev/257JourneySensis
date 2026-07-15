import SwiftUI
import UIKit

enum LayoutMetrics {
    static let tabBarContentHeight: CGFloat = 64
}

struct AppBackgroundView: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(
                    colors: [
                        Color("AppBackground"),
                        Color("AppSurface").opacity(0.85),
                        Color("AppBackground")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Image("bg_travel_atmosphere")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .opacity(0.18)
                    .allowsHitTesting(false)

                Path { path in
                    let step: CGFloat = 36
                    var x: CGFloat = 0
                    while x < geo.size.width {
                        var y: CGFloat = 0
                        while y < geo.size.height {
                            path.addEllipse(in: CGRect(x: x, y: y, width: 1.5, height: 1.5))
                            y += step
                        }
                        x += step
                    }
                }
                .fill(Color("AppPrimary").opacity(0.04))
                .allowsHitTesting(false)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
    }
}

struct SurfaceCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color("AppSurface"),
                                Color("AppSurface").opacity(0.92)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.black.opacity(0.35), radius: 10, x: 0, y: 6)
                    .shadow(color: Color("AppPrimary").opacity(0.08), radius: 4, x: 0, y: 1)
            )
    }
}

extension View {
    func surfaceCard() -> some View {
        modifier(SurfaceCardModifier())
    }

    func dismissKeyboardOnTap() -> some View {
        simultaneousGesture(
            TapGesture().onEnded { _ in
                UIApplication.shared.sendAction(
                    #selector(UIResponder.resignFirstResponder),
                    to: nil,
                    from: nil,
                    for: nil
                )
            }
        )
    }

    func screenRoot() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Color("AppBackground"))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(minHeight: 44)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color("AppPrimary"), Color("AppAccent")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color("AppPrimary").opacity(0.35), radius: configuration.isPressed ? 2 : 8, x: 0, y: configuration.isPressed ? 1 : 4)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct BannerImageView: View {
    let name: String
    var height: CGFloat = 120

    var body: some View {
        Color.clear
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .overlay {
                Image(name)
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
            .overlay(
                LinearGradient(
                    colors: [
                        Color("AppBackground").opacity(0.05),
                        Color("AppBackground").opacity(0.55)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

struct EmptyStateView: View {
    let symbol: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: symbol)
                .font(.system(size: 56, weight: .light))
                .foregroundStyle(Color("AppPrimary"))
                .shadow(color: Color("AppPrimary").opacity(0.35), radius: 12, x: 0, y: 4)

            Text(message)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color("AppTextSecondary"))
                .padding(.horizontal, 28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct SuccessCheckOverlay: View {
    @Binding var isVisible: Bool

    var body: some View {
        if isVisible {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color("AppAccent"))
                .shadow(color: Color("AppAccent").opacity(0.5), radius: 12)
                .transition(.scale.combined(with: .opacity))
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isVisible = false
                        }
                    }
                }
        }
    }
}

struct AchievementBannerView: View {
    let title: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "star.fill")
                .foregroundStyle(Color("AppPrimary"))
            VStack(alignment: .leading, spacing: 2) {
                Text("Achievement Unlocked")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color.black.opacity(0.4), radius: 12, x: 0, y: 6)
                .shadow(color: Color("AppPrimary").opacity(0.2), radius: 6, x: 0, y: 2)
        )
        .padding(.horizontal, 16)
    }
}
