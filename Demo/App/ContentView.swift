import MercuryFloatingTabBar
import SwiftUI

private enum DemoTab: Hashable {
    case home
    case search
    case favorites
    case profile
}

struct ContentView: View {
    /// `nil` lets the bar pick the best place for the device.
    @AppStorage("tabBarPlacement") private var placement: FloatingTabBarPlacement?
    @State private var selection: DemoTab = .home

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
            title: "My Account",
            systemImage: "person",
            selectedSystemImage: "person.fill"
        )
    ]

    private let style = FloatingTabBarStyle(
        selectedColor: .white,
        unselectedColor: .white.opacity(0.55),
        backgroundColor: .indigo.opacity(0.24)
    )

    var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                LazyVStack(spacing: 16) {
                    Picker("Tab bar konumu", selection: $placement) {
                        Text("Otomatik").tag(FloatingTabBarPlacement?.none)
                        Text("Alt").tag(FloatingTabBarPlacement?.some(.bottom))
                        Text("Sol").tag(FloatingTabBarPlacement?.some(.leading))
                        Text("Sağ").tag(FloatingTabBarPlacement?.some(.trailing))
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("Tab bar konumu")

                    ForEach(1...30, id: \.self) { row in
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.white.opacity(0.1))
                            .frame(height: 118)
                            .overlay {
                                Text("Satır \(row)")
                                    .foregroundStyle(.white.opacity(0.8))
                            }
                    }
                }
                .padding(16)
                .id("content")
            }
            .minimizesTabBar()
            .background {
                LinearGradient(
                    colors: [.indigo.opacity(0.42), .black],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            }
            .floatingTabBar(selection: $selection, tabs: tabs, style: style, placement: placement) { _ in
                withAnimation { reader.scrollTo("content", anchor: .top) }
            }
        }
        .preferredColorScheme(.dark)
    }
}
