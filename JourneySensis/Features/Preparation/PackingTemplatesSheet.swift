import SwiftUI

struct PackingTemplatesSheet: View {
    let onSelect: (PackingTemplate) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color("AppBackground").ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 12) {
                        Text("Choose a template to add suggested packing items.")
                            .font(.subheadline)
                            .foregroundStyle(Color("AppTextSecondary"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)
                            .padding(.top, 8)

                        ForEach(PackingTemplate.allCases) { template in
                            Button {
                                HapticFeedback.tap()
                                onSelect(template)
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: template.symbolName)
                                        .font(.title3)
                                        .foregroundStyle(Color("AppPrimary"))
                                        .frame(width: 36)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(template.title)
                                            .font(.headline)
                                            .foregroundStyle(Color("AppTextPrimary"))
                                        Text(template.categories.map(\.title).joined(separator: " · "))
                                            .font(.caption)
                                            .foregroundStyle(Color("AppTextSecondary"))
                                            .lineLimit(1)
                                    }

                                    Spacer()
                                }
                                .padding(16)
                                .frame(minHeight: 44)
                                .surfaceCard()
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Smart Templates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        HapticFeedback.tap()
                        dismiss()
                    }
                    .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            .toolbarBackground(Color("AppSurface"), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .presentationDetents([.medium, .large])
    }
}
