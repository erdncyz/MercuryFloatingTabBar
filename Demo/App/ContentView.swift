import MercuryFloatingTabBar
import SwiftUI

private enum DemoTab: Hashable {
    case home
    case search
    case favorites
    case profile
}
struct ContentView: View {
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
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [.indigo.opacity(0.42), .black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                LazyVStack(spacing: 16) {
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
                )
            )
            .padding(.bottom, 8)
        }
        .preferredColorScheme(.dark)
    }
}
