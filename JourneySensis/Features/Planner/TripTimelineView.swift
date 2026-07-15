import SwiftUI

struct TripTimelineView: View {
    @EnvironmentObject private var store: AppDataStore

    private var sortedDestinations: [Destination] {
        store.destinations.sorted { $0.date < $1.date }
    }

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }

    var body: some View {
        ZStack {
            AppBackgroundView()

            if sortedDestinations.isEmpty {
                EmptyStateView(
                    symbol: "timeline.selection",
                    message: "Add destinations to see your trip timeline."
                )
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(sortedDestinations.enumerated()), id: \.element.id) { index, destination in
                            timelineRow(
                                destination: destination,
                                isLast: index == sortedDestinations.count - 1
                            )
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
        }
        .navigationTitle("Trip Timeline")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color("AppBackground"), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func timelineRow(destination: Destination, isLast: Bool) -> some View {
        let stage = store.timelineStage(for: destination)

        return HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Circle()
                    .fill(Color("AppPrimary"))
                    .frame(width: 14, height: 14)
                    .shadow(color: Color("AppPrimary").opacity(0.4), radius: 4, y: 1)

                if !isLast {
                    Rectangle()
                        .fill(Color("AppTextSecondary").opacity(0.35))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }
            .frame(width: 14)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(destination.name)
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(1)
                    Spacer()
                    Text(stage.rawValue)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color("AppBackground"))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color("AppPrimary")))
                }

                Text(destination.country.isEmpty ? "Country not set" : destination.country)
                    .font(.subheadline)
                    .foregroundStyle(Color("AppTextSecondary"))

                Text(dateFormatter.string(from: destination.date))
                    .font(.caption)
                    .foregroundStyle(Color("AppAccent"))

                if !destination.note.isEmpty {
                    Text(destination.note)
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                        .lineLimit(3)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .surfaceCard()
            .padding(.bottom, 14)
        }
    }
}
