import SwiftUI

struct ToolsHubView: View {
    private enum ToolTab: String, CaseIterable {
        case packing = "Packing"
        case phrases = "Phrases"
        case planner = "Planner"
    }

    @State private var selected: ToolTab = .packing

    var body: some View {
        ZStack {
            AppBackgroundView()

            VStack(spacing: 0) {
                Picker("Tools", selection: $selected) {
                    ForEach(ToolTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 10)
                .onChange(of: selected) { _ in
                    HapticFeedback.tap()
                }

                Group {
                    switch selected {
                    case .packing:
                        Feature2View()
                    case .phrases:
                        Feature3View()
                    case .planner:
                        PlannerHubView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
            }
        }
        .screenRoot()
        .dismissKeyboardOnTap()
    }
}
