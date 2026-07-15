import SwiftUI

struct PlannerHubView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                ScrollView {
                    VStack(spacing: 12) {
                        plannerLink(
                            title: "Trip Timeline",
                            detail: "Follow each trip from planned to visited.",
                            symbol: "timeline.selection",
                            destination: TripTimelineView()
                        )
                        plannerLink(
                            title: "Day Plan",
                            detail: "Organize morning, afternoon, and evening.",
                            symbol: "sun.horizon.fill",
                            destination: DayPlanView()
                        )
                        plannerLink(
                            title: "Budget Notes",
                            detail: "Track trip spending notes on device.",
                            symbol: "note.text",
                            destination: BudgetNotesView()
                        )
                        plannerLink(
                            title: "Travel Documents",
                            detail: "Checklist for passport, tickets, and more.",
                            symbol: "doc.text.fill",
                            destination: DocumentsChecklistView()
                        )
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Planner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .screenRoot()
    }

    private func plannerLink<Destination: View>(
        title: String,
        detail: String,
        symbol: String,
        destination: Destination
    ) -> some View {
        NavigationLink {
            destination
        } label: {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.title3)
                    .foregroundStyle(Color("AppPrimary"))
                    .frame(width: 36)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                        .multilineTextAlignment(.leading)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(16)
            .frame(minHeight: 44)
            .surfaceCard()
        }
        .buttonStyle(.plain)
        .simultaneousGesture(TapGesture().onEnded {
            HapticFeedback.tap()
        })
    }
}
