import SwiftUI

struct StatsView: View {
    @EnvironmentObject private var store: AppDataStore

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var packingProgress: Double {
        let total = store.checklists.reduce(0) { $0 + $1.items.count }
        guard total > 0 else { return 0 }
        let done = store.checklists.reduce(0) { $0 + $1.items.filter(\.isDone).count }
        return Double(done) / Double(total)
    }

    private var plannedCount: Int {
        store.destinations.filter { !$0.visited }.count
    }

    private var visitedCount: Int {
        store.destinations.filter(\.visited).count
    }

    private var favoritesCount: Int {
        store.favoritePhrases.count
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                ScrollView {
                    VStack(spacing: 16) {
                        overviewGrid
                            .padding(.horizontal, 16)
                            .padding(.top, 8)

                        progressCard
                            .padding(.horizontal, 16)

                        breakdownCard
                            .padding(.horizontal, 16)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Achievements")
                                .font(.headline)
                                .foregroundStyle(Color("AppTextPrimary"))
                                .padding(.horizontal, 16)

                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(AchievementCatalog.all) { achievement in
                                    AchievementBadge(
                                        achievement: achievement,
                                        unlockedAt: store.achievementsUnlocked[achievement.id]
                                    )
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.bottom, 24)
                    }
                    .frame(maxWidth: .infinity)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .screenRoot()
    }

    private var overviewGrid: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            statTile(title: "Destinations", value: "\(store.destinationsAdded)", symbol: "mappin.circle.fill")
            statTile(title: "Trips Done", value: "\(store.tripsCompleted)", symbol: "airplane.circle.fill")
            statTile(title: "Pack Lists", value: "\(store.checklistsCompleted)", symbol: "checkmark.circle.fill")
            statTile(title: "Streak", value: "\(store.streakDays)d", symbol: "flame.fill")
            statTile(title: "Minutes", value: "\(store.totalMinutesUsed)", symbol: "clock.fill")
            statTile(title: "Phrases", value: "\(favoritesCount)", symbol: "star.fill")
        }
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Packing Progress")
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))
                Spacer()
                Text("\(Int(packingProgress * 100))%")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color("AppPrimary"))
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color("AppBackground").opacity(0.55))
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [Color("AppPrimary"), Color("AppAccent")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(8, geo.size.width * packingProgress))
                }
            }
            .frame(height: 12)

            Text("\(store.checklists.reduce(0) { $0 + $1.items.filter(\.isDone).count }) of \(store.checklists.reduce(0) { $0 + $1.items.count }) items packed")
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private var breakdownCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Trip Breakdown")
                .font(.headline)
                .foregroundStyle(Color("AppTextPrimary"))

            HStack(spacing: 10) {
                breakdownChip(title: "Planned", value: "\(plannedCount)", color: Color("AppPrimary"))
                breakdownChip(title: "Visited", value: "\(visitedCount)", color: Color("AppAccent"))
                breakdownChip(title: "Awards", value: "\(store.unlockedAchievementCount)/\(AchievementCatalog.all.count)", color: Color("AppPrimary"))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func statTile(title: String, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(Color("AppPrimary"))

            Text(value)
                .font(.title2.bold())
                .foregroundStyle(Color("AppTextPrimary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(title)
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func breakdownChip(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline)
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color("AppBackground").opacity(0.45))
        )
    }
}
