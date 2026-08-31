//
//  FloatingTabBar.swift
//  MercuryFloatingTabBar
//

import SwiftUI

public struct FloatingTabBar<ID: Hashable>: View {

    @Binding private var selection: ID
    private let tabs: [FloatingTabItem<ID>]
    private let style: FloatingTabBarStyle

    @ObservedObject private var scrollState: TabBarScrollState

    public init(
        selection: Binding<ID>,
        tabs: [FloatingTabItem<ID>],
        scrollState: TabBarScrollState = TabBarScrollState(),
        style: FloatingTabBarStyle = .default
    ) {
        self._selection = selection
        self.tabs = tabs
        self.scrollState = scrollState
        self.style = style
    }

    private var isCompact: Bool { scrollState.isCompact }

    private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    private var iconSize: CGFloat { style.iconSize }

    private let expandedMaxWidth: CGFloat = 358

    public var body: some View {
        HStack(spacing: isCompact ? (isPad ? 18 : 10) : 0) {
            ForEach(tabs) { tab in
                tabButton(tab)
            }
        }
        .padding(.horizontal, isCompact ? (isPad ? 14 : 10) : 6)
        .padding(.vertical, isCompact ? (isPad ? 8 : 6) : 8)
        .background(barBackground)
        .frame(maxWidth: expandedMaxWidth)
        .padding(.horizontal, 16)
        .animation(
            isCompact ? style.compactAnimation : style.expandAnimation,
            value: isCompact
        )
        .animation(.easeInOut(duration: 0.25), value: tabs.count)
    }

    private func tabButton(_ tab: FloatingTabItem<ID>) -> some View {
        let isSelected = selection == tab.id

        return Button {
            guard selection != tab.id else { return }
            withAnimation(.easeInOut(duration: 0.2)) {
                selection = tab.id
            }
        } label: {
            VStack(spacing: 4) {
                (isSelected ? tab.selectedIcon : tab.icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                    .foregroundStyle(isSelected ? style.selectedColor : style.unselectedColor)

                if style.showsTitles, !tab.title.isEmpty, !isCompact {
                    Text(tab.title)
                        .font(style.titleFont)
                        .fontWeight(isSelected ? .semibold : .medium)
                        .foregroundStyle(isSelected ? style.selectedColor : style.unselectedColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .multilineTextAlignment(.center)
                        .transition(
                            .opacity.combined(
                                with: .scale(scale: 0.92, anchor: .top)
                            )
                        )
                }
            }
            .frame(maxWidth: isCompact ? nil : .infinity)
            .padding(.vertical, isCompact ? (isPad ? 10 : 8) : 6)
            .padding(.horizontal, isCompact ? (isPad ? 10 : 8) : 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var barBackground: some View {
        if #available(iOS 26.0, *), style.usesLiquidGlassWhenAvailable {
            Capsule()
                .fill(Color.clear)
                .glassEffect(liquidGlass, in: Capsule())
        } else {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .fill(style.backgroundColor)
                )
                .overlay(
                    Capsule()
                        .strokeBorder(style.borderColor, lineWidth: style.borderWidth)
                )
                .shadow(color: style.shadowColor, radius: style.shadowRadius, x: 0, y: 6)
        }
    }

    @available(iOS 26.0, *)
    private var liquidGlass: Glass {
        switch style.liquidGlassStyle {
        case .regular:
            return .regular.tint(style.backgroundColor)
        case .clear:
            return .clear.tint(style.backgroundColor)
        }
    }
}

#if DEBUG
private enum PreviewTab: Hashable { case home, search, reels, profile }

#Preview {
    struct Demo: View {
        @State private var selection: PreviewTab = .home
        @StateObject private var scrollState = TabBarScrollState()

        private let tabs: [FloatingTabItem<PreviewTab>] = [
            FloatingTabItem(id: .home, title: "Home", systemImage: "house", selectedSystemImage: "house.fill"),
            FloatingTabItem(id: .search, title: "Search", systemImage: "magnifyingglass"),
            FloatingTabItem(id: .reels, title: "Reels", systemImage: "play.rectangle", selectedSystemImage: "play.rectangle.fill"),
            FloatingTabItem(id: .profile, title: "Profile", systemImage: "person", selectedSystemImage: "person.fill")
        ]

        var body: some View {
            ZStack(alignment: .bottom) {
                Color.black.ignoresSafeArea()

                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(0..<40, id: \.self) { index in
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.08))
                                .frame(height: 120)
                                .overlay(
                                    Text("Row \(index)")
                                        .foregroundStyle(.white.opacity(0.6))
                                )
                        }

                        Color.clear
                            .frame(height: 120)

                        Color.clear
                            .frame(height: 1)
                            .tabBarBottomAnchor(scrollState)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
                .minimizesTabBar(scrollState)

                FloatingTabBar(selection: $selection, tabs: tabs, scrollState: scrollState)
            }
            .preferredColorScheme(.dark)
        }
    }
    return Demo()
}
#endif
