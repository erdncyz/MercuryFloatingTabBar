import MercuryFloatingTabBar
import SwiftUI

private enum DemoTab: Hashable {
    case home
    case search
    case favorites
    case profile
}
struct ContentView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("landscapeTabBarPlacement") private var landscapePlacement: FloatingTabBarPlacement = .trailing
    @State private var selection: DemoTab = .home
    @StateObject private var scrollState = TabBarScrollState()

    private let tabs: [FloatingTabItem<DemoTab>] = [
        FloatingTabItem(
            id: .home,
            title: "Ana Sayfa",
            systemImage: "house",
            selectedSystemImage: "house.fill"
        ),
        FloatingTabItem(
            id: .search,
            title: "Ara",
            systemImage: "magnifyingglass"
        ),
        FloatingTabItem(
            id: .favorites,
            title: "Favoriler",
            systemImage: "heart",
            selectedSystemImage: "heart.fill"
        ),
        FloatingTabItem(
            id: .profile,
            title: "Profil",
            systemImage: "person",
            selectedSystemImage: "person.fill"
        )
    ]

    var body: some View {
        GeometryReader { geometry in
            let isLandscape = geometry.size.width > geometry.size.height
            let placement: FloatingTabBarPlacement = isLandscape
                ? landscapePlacement : .bottom

            ZStack(alignment: placement.alignment) {
                LinearGradient(
                    colors: [.indigo.opacity(0.42), .black],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    LazyVStack(spacing: 16) {
                        Picker("Yatay ekranda tab bar konumu", selection: $landscapePlacement) {
                            Text("Alt").tag(FloatingTabBarPlacement.bottom)
                            Text("Sol").tag(FloatingTabBarPlacement.leading)
                            Text("Sağ").tag(FloatingTabBarPlacement.trailing)
                        }
                        .pickerStyle(.segmented)
                        .accessibilityLabel("Yatay ekranda tab bar konumu")
                        ForEach(1...30, id: \.self) { row in
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white.opacity(0.1))
                                .frame(height: 118)
                                .overlay {
                                    Text("Satır \(row)")
                                        .foregroundStyle(.white.opacity(0.8))
                                }
                        }

                        Color.clear
                            .frame(height: 110)

                        Color.clear
                            .frame(height: 1)
                            .tabBarBottomAnchor(scrollState)
                    }
                    .padding(16)
                }
                .minimizesTabBar(scrollState)

                FloatingTabBar(
                    selection: $selection,
                    tabs: tabs,
                    scrollState: scrollState,
                    style: FloatingTabBarStyle(
                        selectedColor: .white,
                        unselectedColor: .white.opacity(0.55),
                        backgroundColor: .indigo.opacity(0.24)
                    ),
                    placement: placement
                )
                .padding(placement.isVertical ? .horizontal : .bottom, isLandscape ? 8 : 0)
                // Match the physical edge gap of the bottom bar, including
                // the home-indicator inset, rather than the wider landscape inset.
                .padding(
                    placement == .leading ? .leading : .trailing,
                    placement.isVertical
                        ? geometry.safeAreaInsets.bottom - (placement == .leading
                            ? geometry.safeAreaInsets.leading
                            : geometry.safeAreaInsets.trailing)
                        : 0
                )
                // The safe area's midpoint is shifted by unequal top/bottom
                // insets. Correct only side placements to the screen midpoint.
                .offset(
                    y: placement.isVertical
                        ? (geometry.safeAreaInsets.bottom - geometry.safeAreaInsets.top) / 2
                        : 0
                )
            }
            .animation(
                reduceMotion ? nil : FloatingTabBarStyle.default.placementAnimation,
                value: placement
            )
        }
        .preferredColorScheme(.dark)
    }
}
