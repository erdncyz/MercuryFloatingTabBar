//
//  FloatingTabBar.swift
//  MercuryFloatingTabBar
//

import SwiftUI

public struct FloatingTabBar<ID: Hashable>: View {

    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var indicatorNamespace
    @Namespace private var dragCoordinateSpace
    @State private var tabFrames: [ID: CGRect] = [:]
    @GestureState private var drag: TabBarDragSession<ID>?

    private var activeDrag: TabBarDragSession<ID>? {
        guard let drag, drag.placement == placement,
              tabs.contains(where: { $0.id == drag.originID }) else { return nil }
        return drag
    }

    private var dragOffset: CGSize {
        guard let drag = activeDrag else { return .zero }
        return TabBarDragGeometry.offset(
            translation: drag.translation,
            origin: drag.originFrame,
            frames: tabs.compactMap { tabFrames[$0.id] },
            vertical: placement.isVertical
        )
    }

    private var highlightedID: ID {
        guard let drag = activeDrag else { return selection }
        let measured = tabs.compactMap { tab -> (ID, CGRect)? in
            guard let frame = tabFrames[tab.id] else { return nil }
            return (tab.id, frame)
        }
        let point = CGPoint(
            x: drag.originFrame.midX + dragOffset.width,
            y: drag.originFrame.midY + dragOffset.height
        )
        guard let index = TabBarDragGeometry.nearestIndex(
            to: point, frames: measured.map { $0.1 }, vertical: placement.isVertical
        ) else { return selection }
        return measured[index].0
    }

    @Binding private var selection: ID
    private let tabs: [FloatingTabItem<ID>]
    private let style: FloatingTabBarStyle
    private let placement: FloatingTabBarPlacement

    @ObservedObject private var scrollState: TabBarScrollState

    public init(
        selection: Binding<ID>,
        tabs: [FloatingTabItem<ID>],
        scrollState: TabBarScrollState = TabBarScrollState(),
        style: FloatingTabBarStyle = .default,
        placement: FloatingTabBarPlacement = .bottom
    ) {
        self._selection = selection
        self.tabs = tabs
        self.scrollState = scrollState
        self.style = style
        self.placement = placement
    }

    private var usesNativeSelection: Bool {
        if #available(iOS 26.0, *) { return style.usesLiquidGlassWhenAvailable }
        return false
    }

    private var isCompact: Bool { activeDrag?.wasCompact ?? scrollState.isCompact }

    private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    private var iconSize: CGFloat { style.iconSize }

    private let expandedMaxWidth: CGFloat = 358

    // Compact cells are square, with only the outer glass padding around them.
    private var sideWidth: CGFloat {
        isCompact ? sideTabHeight + 12 : max(80, iconSize + 48)
    }
    private var sideTabHeight: CGFloat {
        isCompact ? max(48, iconSize + 16) : max(68, iconSize + 36)
    }

    public var body: some View {
        tabButtonsContainer
            .coordinateSpace(name: dragCoordinateSpace)
            .onPreferenceChange(TabBarFramesKey<ID>.self) { tabFrames = $0 }
            .highPriorityGesture(indicatorDrag, including: usesNativeSelection ? .none : .all)
            .padding(.horizontal, placement.isVertical ? 6 : (isCompact ? (isPad ? 14 : 10) : 6))
            .padding(.vertical, placement.isVertical ? 6 : (isCompact ? (isPad ? 8 : 6) : 8))
            .background {
                // The native selection control already draws its own glass shell.
                if !usesNativeSelection {
                    barBackground
                }
            }
            .frame(maxWidth: placement.isVertical ? nil : expandedMaxWidth)
            .padding(placement.isVertical ? .vertical : .horizontal, 16)
            .animation(
                isCompact ? style.compactAnimation : style.expandAnimation,
                value: isCompact
            )
            .animation(style.selectionAnimation, value: selection)
            .animation(style.selectionAnimation, value: activeDrag == nil)
            .animation(style.placementAnimation, value: placement)
            .animation(style.placementAnimation, value: tabs.count)
            .animation(style.expandAnimation, value: style.showsTitles)
            .transaction { transaction in
                if reduceMotion { transaction.animation = nil }
            }
    }

    @ViewBuilder
    private var tabButtonsContainer: some View {
        if #available(iOS 26.0, *), style.usesLiquidGlassWhenAvailable {
            tabButtons
                .hidden()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
                .background {
                    NativeTabSelection(
                        tabs: tabs, selection: $selection,
                        vertical: placement.isVertical,
                        indicatorColor: style.selectedIndicatorColor,
                        rightToLeft: layoutDirection == .rightToLeft
                    )
                }
                .overlay {
                    nativeTabLabels
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
        } else {
            tabButtons
        }
    }

    private var nativeTabLabels: some View {
        let layout = placement.isVertical
            ? AnyLayout(VStackLayout(spacing: 0))
            : AnyLayout(HStackLayout(spacing: 0))

        return layout {
            ForEach(tabs) { tab in
                tabContent(tab, isSelected: selection == tab.id)
                    .frame(width: placement.isVertical
                        ? (sideWidth - 12) * (isCompact ? 1 : 0.72) : nil)
                    .frame(
                        maxWidth: placement.isVertical ? nil : .infinity,
                        maxHeight: placement.isVertical ? .infinity : nil
                    )
            }
        }
    }

    private var tabButtons: some View {
        let spacing: CGFloat = placement.isVertical ? 0 : (isCompact ? (isPad ? 18 : 10) : 0)
        let layout = placement.isVertical
            ? AnyLayout(VStackLayout(spacing: spacing))
            : AnyLayout(HStackLayout(spacing: spacing))

        return layout {
            ForEach(tabs) { tab in
                tabButton(tab)
            }
        }
    }

    private func tabButton(_ tab: FloatingTabItem<ID>) -> some View {
        let isSelected = selection == tab.id

        return Button {
            guard activeDrag == nil, selection != tab.id else { return }
            selection = tab.id
        } label: {
            tabLabel(tab, isSelected: highlightedID == tab.id)
        }
        .buttonStyle(.plain)
        .background {
            GeometryReader { geometry in
                Color.clear.preference(
                    key: TabBarFramesKey<ID>.self,
                    value: [tab.id: geometry.frame(in: .named(dragCoordinateSpace))]
                )
            }
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private func tabLabel(
        _ tab: FloatingTabItem<ID>,
        isSelected: Bool
    ) -> some View {
        let label = tabContent(tab, isSelected: isSelected)
        // Keep the label inside the circle's narrower upper/lower chords.
        .frame(width: placement.isVertical ? (sideWidth - 12) * (isCompact ? 1 : 0.72) : nil)
        .frame(
            width: placement.isVertical ? sideWidth - 12 : nil,
            height: placement.isVertical ? sideTabHeight : nil
        )
        .frame(maxWidth: !placement.isVertical && !isCompact ? .infinity : nil)
        .padding(.vertical, placement.isVertical ? 0 : (isCompact ? (isPad ? 12 : 10) : 8))
        .padding(.horizontal, placement.isVertical ? 0 : (isCompact ? (isPad ? 10 : 8) : 4))
        .contentShape(Rectangle())

        if usesNativeSelection {
            label
        } else {
            label
                .background {
                    if (activeDrag?.originID ?? selection) == tab.id {
                        indicatorShape
                            .fill(style.selectedIndicatorColor)
                            .matchedGeometryEffect(
                                id: "selected-tab-indicator",
                                in: indicatorNamespace
                            )
                            .offset(dragOffset)
                            .transaction { if activeDrag != nil { $0.animation = nil } }
                    }
                }
        }
    }

    private func tabContent(_ tab: FloatingTabItem<ID>, isSelected: Bool) -> some View {
        VStack(spacing: isCompact ? 0 : (placement.isVertical ? 2 : 4)) {
            ZStack {
                tab.icon
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .opacity(isSelected ? 0 : 1)
                tab.selectedIcon
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .opacity(isSelected ? 1 : 0)
            }
            .frame(width: iconSize, height: iconSize)
            .foregroundStyle(isSelected ? style.selectedColor : style.unselectedColor)

            if style.showsTitles, !tab.title.isEmpty {
                Text(tab.title)
                    .font(style.titleFont)
                    .foregroundStyle(isSelected ? style.selectedColor : style.unselectedColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .multilineTextAlignment(.center)
                    .frame(height: isCompact ? 0 : nil)
                    .opacity(isCompact ? 0 : 1)
                    .clipped()
                    .accessibilityHidden(isCompact)
            }
        }
    }

    private var indicatorDrag: some Gesture {
        DragGesture(minimumDistance: 8, coordinateSpace: .named(dragCoordinateSpace))
            .updating($drag) { value, state, transaction in
                if state == nil {
                    guard let frame = tabFrames[selection], frame.contains(value.startLocation) else { return }
                    let along = placement.isVertical ? value.translation.height : value.translation.width
                    let across = placement.isVertical ? value.translation.width : value.translation.height
                    guard abs(along) > abs(across) else { return }
                    state = TabBarDragSession(
                        originID: selection, originFrame: frame,
                        placement: placement, wasCompact: scrollState.isCompact,
                        translation: value.translation
                    )
                }
                transaction.animation = nil
                state?.translation = value.translation
            }
            .onEnded { value in
                guard let drag = activeDrag else { return }
                let measured = tabs.compactMap { tab -> (ID, CGRect)? in
                    guard let frame = tabFrames[tab.id] else { return nil }
                    return (tab.id, frame)
                }
                let offset = TabBarDragGeometry.offset(
                    translation: value.translation, origin: drag.originFrame,
                    frames: measured.map { $0.1 }, vertical: placement.isVertical
                )
                let point = CGPoint(x: drag.originFrame.midX + offset.width,
                                    y: drag.originFrame.midY + offset.height)
                guard let index = TabBarDragGeometry.nearestIndex(
                    to: point, frames: measured.map { $0.1 }, vertical: placement.isVertical
                ) else { return }
                withAnimation(reduceMotion ? nil : style.selectionAnimation) {
                    selection = measured[index].0
                }
            }
    }

    // One view structure preserves label and indicator identity across placements.
    private var indicatorShape: AnyShape {
        placement.isVertical ? AnyShape(Circle()) : AnyShape(Capsule())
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

    @available(iOS 26.0, *)
    private var indicatorLiquidGlass: Glass {
        switch style.liquidGlassStyle {
        case .regular:
            return .regular.tint(style.selectedIndicatorColor).interactive()
        case .clear:
            return .clear.tint(style.selectedIndicatorColor).interactive()
        }
    }
}

private struct TabBarDragSession<ID: Hashable> {
    let originID: ID
    let originFrame: CGRect
    let placement: FloatingTabBarPlacement
    let wasCompact: Bool
    var translation: CGSize
}

private struct TabBarFramesKey<ID: Hashable>: PreferenceKey {
    static var defaultValue: [ID: CGRect] { [:] }
    static func reduce(value: inout [ID: CGRect], nextValue: () -> [ID: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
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
