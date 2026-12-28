//
//  FloatingTabBar.swift
//  MercuryFloatingTabBar
//

import SwiftUI

/// The tab bar on its own, for apps that position it themselves.
///
/// Prefer ``SwiftUICore/View/floatingTabBar(selection:tabs:scrollState:style:placement:isHidden:onReselect:)``,
/// which also finds the right place on every device.
public struct FloatingTabBar<ID: Hashable>: View {

    @Binding private var selection: ID
    private let tabs: [FloatingTabItem<ID>]
    private let style: FloatingTabBarStyle
    private let placement: FloatingTabBarPlacement
    private let onReselect: ((ID) -> Void)?

    @ObservedObject private var scrollState: TabBarScrollState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - selection: The `id` of the selected tab.
    ///   - tabs: The tabs, from leading to trailing or from top to bottom.
    ///   - scrollState: Decides when the bar is compact. Pass the same state to
    ///     `minimizesTabBar(_:)` on your scroll view.
    ///   - style: Colors, sizes and animations.
    ///   - placement: Which way the bar runs. Your own layout moves it there.
    ///   - onReselect: Called when the selected tab is tapped again, for example
    ///     to scroll its content back to the top.
    public init(
        selection: Binding<ID>,
        tabs: [FloatingTabItem<ID>],
        scrollState: TabBarScrollState = TabBarScrollState(),
        style: FloatingTabBarStyle = .default,
        placement: FloatingTabBarPlacement = .bottom,
        onReselect: ((ID) -> Void)? = nil
    ) {
        self._selection = selection
        self.tabs = tabs
        self.scrollState = scrollState
        self.style = style
        self.placement = placement
        self.onReselect = onReselect
    }

    public var body: some View {
        TabBarSurface(
            selection: $selection,
            tabs: tabs,
            style: style,
            placement: placement,
            isCompact: scrollState.isCompact,
            onReselect: onReselect
        )
        .padding(placement.isVertical ? .vertical : .horizontal, 16)
        // The glass capsule has no padding of its own. This keeps it where it
        // was in earlier versions.
        .padding(.horizontal, style.usesNativeGlass ? 6 : 0)
        .padding(.vertical, style.usesNativeGlass ? (placement.isVertical ? 6 : 8) : 0)
        .animation(reduceMotion ? nil : style.placementAnimation, value: placement)
        .modifier(ExpandsOnSelection(selection: selection, scrollState: scrollState))
    }
}

/// Shows the whole bar when another tab comes to the front. Its content may have
/// nothing to scroll, and could never expand the bar by itself.
struct ExpandsOnSelection<ID: Hashable>: ViewModifier {
    let selection: ID
    let scrollState: TabBarScrollState

    func body(content: Content) -> some View {
        content.onChange(of: selection) { _ in scrollState.expand() }
    }
}

/// The bar itself. Knows nothing about its place on the screen.
struct TabBarSurface<ID: Hashable>: View {
    @Binding var selection: ID
    let tabs: [FloatingTabItem<ID>]
    let style: FloatingTabBarStyle
    let placement: FloatingTabBarPlacement
    /// The free length of the system's bar strip, if the bar sits there. Only a
    /// resting finger expands it there.
    var stripLength: CGFloat?
    let isCompact: Bool
    let onReselect: ((ID) -> Void)?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityLargeContentViewerEnabled) private var enlargesHeldTab
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.isEnabled) private var isEnabled
    @State private var press: TabBarPress?
    /// Content may keep scrolling under a pressed bar. The bar waits for the finger.
    @State private var isCompactWhilePressed: Bool?

    private var isInStrip: Bool { stripLength != nil }

    private var isExpanded: Bool {
        isInStrip
            ? press?.isHeld == true && !enlargesHeldTab
                && style.showsTitles && tabs.contains { !$0.title.isEmpty }
            : !(isCompactWhilePressed ?? isCompact)
    }

    private var selectedIndex: Int? { tabs.firstIndex { $0.id == selection } }

    var body: some View {
        let metrics = TabBarMetrics(
            isVertical: placement.isVertical,
            stripLength: stripLength.map {
                $0 - (style.usesNativeGlass ? 0 : 2 * TabBarSurfacePadding.verticalBar)
            },
            isExpanded: isExpanded,
            showsTitles: style.showsTitles,
            iconSize: style.iconSize,
            tabCount: tabs.count,
            isRegularWidth: horizontalSizeClass == .regular
        )
        let resizeAnimation = reduceMotion ? nil : (isExpanded ? style.expandAnimation : style.compactAnimation)

        cells(metrics)
            .background { indicator }
            .opacity(isEnabled ? 1 : 0.5)
            // SwiftUI would let the touches on a disabled bar through to the content below.
            .overlay { selectionControl.environment(\.isEnabled, true) }
            .modifier(TabBarAccessibility(
                tabs: tabs, selectedIndex: selectedIndex, isVertical: placement.isVertical, activate: activate
            ))
            .modifier(TabBarCapsule(
                style: style,
                // A capsule would cut into the titles of the held bar in the strip.
                shape: isInStrip
                    ? AnyShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    : AnyShape(Capsule()),
                isVertical: placement.isVertical,
                isPressed: press != nil
            ))
            .animation(resizeAnimation, value: isExpanded)
            .animation(reduceMotion ? nil : style.selectionAnimation, value: selection)
            .animation(reduceMotion ? nil : style.placementAnimation, value: tabs.count)
            .animation(reduceMotion ? nil : style.expandAnimation, value: style.showsTitles)
            .onChange(of: press == nil) { isReleased in
                isCompactWhilePressed = isReleased ? nil : isCompact
            }
    }

    private func cells(_ metrics: TabBarMetrics) -> some View {
        let highlightedIndex = press?.index ?? selectedIndex
        // The material capsule already keeps some distance to its cells.
        return TabBarCellsLayout(metrics: metrics, endInset: style.usesNativeGlass ? 8 : 2) {
            ForEach(Array(tabs.enumerated()), id: \.element.id) { index, tab in
                TabBarLabel(
                    icon: tab.icon,
                    selectedIcon: tab.selectedIcon,
                    title: style.showsTitles ? tab.title : "",
                    badge: tab.badge,
                    isSelected: index == highlightedIndex,
                    isPressed: index == press?.index && !reduceMotion,
                    showsTitle: metrics.showsTitles,
                    spacing: metrics.labelSpacing,
                    iconSize: style.iconSize,
                    titleFont: style.titleFont,
                    selectedColor: style.selectedColor,
                    unselectedColor: style.unselectedColor
                )
                .animation(reduceMotion ? nil : .snappy(duration: 0.22), value: press?.index)
                .keepingPlace()
            }
        }
    }

    /// The native lens stands in for the indicator while a finger is down. The
    /// system leaves the lens out when people reduce motion.
    private var usesLens: Bool { style.usesNativeGlass && !reduceMotion }

    /// The tab the indicator rests on, apart from its way with the finger.
    private var indicatorIndex: Int {
        if let drag = press?.drag { return drag.firstIndex }
        // During a short tap the hidden indicator stays on the selected tab, so it
        // can glide to the next one along with the lens. After that it follows the
        // finger unseen.
        if let press, press.isHeld || !usesLens { return press.index }
        return selectedIndex ?? 0
    }

    private var indicator: some View {
        TabBarIndicator(
            index: indicatorIndex,
            tabCount: tabs.count,
            isVertical: placement.isVertical,
            isRightToLeft: layoutDirection == .rightToLeft,
            inset: style.usesNativeGlass ? 2 : 0,
            color: style.selectedIndicatorColor,
            isVisible: press == nil ? selectedIndex != nil : !usesLens,
            fade: reduceMotion ? nil : .easeOut(duration: 0.18),
            dragOffset: press?.drag?.offset ?? .zero
        )
    }

    @ViewBuilder
    private var selectionControl: some View {
        let largeContent = tabs.enumerated().map { index, tab in
            TabLargeContent(title: tab.accessibilityName(index: index), icon: tab.icon)
        }
        if #available(iOS 26.0, *), style.usesLiquidGlassWhenAvailable {
            NativeTabSelection(
                tabs: largeContent,
                selectedIndex: selectedIndex,
                isVertical: placement.isVertical,
                isRightToLeft: layoutDirection == .rightToLeft,
                isEnabled: isEnabled,
                press: $press,
                onSelect: select,
                onReselect: reselect
            )
        } else {
            let rim = TabBarSurfacePadding.size(isVertical: placement.isVertical)
            MaterialTabSelection(
                tabs: largeContent,
                selectedIndex: selectedIndex,
                isVertical: placement.isVertical,
                isRightToLeft: layoutDirection == .rightToLeft,
                isEnabled: isEnabled,
                rim: rim,
                animation: reduceMotion ? nil : style.selectionAnimation,
                press: $press,
                onSelect: select,
                onReselect: reselect
            )
            // Touches on the edge of the capsule would reach the content below it.
            .padding(.horizontal, -rim.width)
            .padding(.vertical, -rim.height)
        }
    }

    private func select(_ index: Int) {
        guard tabs.indices.contains(index), selection != tabs[index].id else { return }
        selection = tabs[index].id
    }

    private func reselect(_ index: Int) {
        guard tabs.indices.contains(index) else { return }
        onReselect?(tabs[index].id)
    }

    private func activate(_ index: Int) {
        guard isEnabled else { return }
        if index == selectedIndex { reselect(index) } else { select(index) }
    }
}

/// The bar's glass or material.
private struct TabBarCapsule: ViewModifier {
    let style: FloatingTabBarStyle
    let shape: AnyShape
    let isVertical: Bool
    let isPressed: Bool

    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *), style.usesLiquidGlassWhenAvailable {
            content
                // Glass blends system colors like `.red` with what is behind it.
                // The style's colors and the badges have to stay as they are.
                .environment(\.backgroundMaterial, nil)
                // Interactive glass lifts the whole bar while it is touched.
                .glassEffect(glass.tint(style.backgroundColor).interactive(isEnabled), in: shape)
        } else {
            let padding = TabBarSurfacePadding.size(isVertical: isVertical)
            content
                .padding(.horizontal, padding.width)
                .padding(.vertical, padding.height)
                .background {
                    shape
                        .fill(.ultraThinMaterial.shadow(.drop(
                            color: style.shadowColor, radius: style.shadowRadius, y: 6
                        )))
                        .overlay { shape.fill(style.backgroundColor) }
                        .overlay {
                            // Twice the width, because the shape cuts the outer half off.
                            shape.stroke(style.borderColor, lineWidth: 2 * style.borderWidth).clipShape(shape)
                        }
                }
                .scaleEffect(isPressed ? 1.02 : 1)
        }
    }

    @available(iOS 26.0, *)
    private var glass: Glass {
        switch style.liquidGlassStyle {
        case .regular: return .regular
        case .clear: return .clear
        }
    }
}

/// The room between the material capsule and its cells. Glass has none.
enum TabBarSurfacePadding {
    static let horizontal: CGFloat = 6
    /// Above and below the cells of a vertical bar.
    static let verticalBar: CGFloat = 6
    /// Above and below the cells of a horizontal bar.
    static let horizontalBar: CGFloat = 8

    static func size(isVertical: Bool) -> CGSize {
        CGSize(width: horizontal, height: isVertical ? verticalBar : horizontalBar)
    }
}

extension FloatingTabBarStyle {
    var usesNativeGlass: Bool {
        if #available(iOS 26.0, *) { return usesLiquidGlassWhenAvailable }
        return false
    }
}

#if DEBUG
private enum PreviewTab: Hashable { case home, search, reels, profile }

#Preview {
    struct Demo: View {
        @State private var selection: PreviewTab = .home

        private let tabs: [FloatingTabItem<PreviewTab>] = [
            FloatingTabItem(id: .home, title: "Home", systemImage: "house", selectedSystemImage: "house.fill"),
            FloatingTabItem(id: .search, title: "Search", systemImage: "magnifyingglass"),
            FloatingTabItem(id: .reels, title: "Reels", systemImage: "play.rectangle", selectedSystemImage: "play.rectangle.fill"),
            FloatingTabItem(id: .profile, title: "Profile", systemImage: "person", selectedSystemImage: "person.fill", badge: "3")
        ]

        var body: some View {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(0..<40, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.indigo.opacity(0.2))
                            .frame(height: 120)
                            .overlay(Text("Row \(index)"))
                    }
                }
                .padding(16)
            }
            .minimizesTabBar()
            .floatingTabBar(selection: $selection, tabs: tabs)
        }
    }
    return Demo()
}
#endif
