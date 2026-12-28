import SwiftUI

public extension View {
    /// Adds a floating tab bar that finds its own place on every device.
    ///
    /// - iPhone and iPad: centered at the bottom.
    /// - iPhone in landscape: on the trailing side, clear of the Dynamic Island.
    /// - iPhone Duo: in the system's bar strip next to the camera, also when the
    ///   device is opened, closed, turned or partly folded.
    ///
    /// The content keeps enough distance to scroll clear of the bar, and the
    /// keyboard covers the bar instead of pushing it up. Apply
    /// ``minimizesTabBar()`` to a scroll view inside to make the bar compact
    /// while people scroll down.
    ///
    /// - Parameters:
    ///   - selection: The `id` of the selected tab.
    ///   - tabs: The tabs, from leading to trailing or from top to bottom.
    ///   - scrollState: Only needed to read or drive the compact state yourself.
    ///   - style: Colors, sizes and animations.
    ///   - placement: `nil` picks the best placement for the device. In a fixed
    ///     placement the bar still avoids the camera and the fold.
    ///   - isHidden: Slides the bar off the screen, for example on a detail screen,
    ///     and lets the content have its room.
    ///   - onReselect: Called when the selected tab is tapped again, for example
    ///     to scroll its content back to the top.
    func floatingTabBar<ID: Hashable>(
        selection: Binding<ID>,
        tabs: [FloatingTabItem<ID>],
        scrollState: TabBarScrollState? = nil,
        style: FloatingTabBarStyle = .default,
        placement: FloatingTabBarPlacement? = nil,
        isHidden: Bool = false,
        onReselect: ((ID) -> Void)? = nil
    ) -> some View {
        modifier(FloatingTabBarModifier(
            selection: selection, tabs: tabs, scrollState: scrollState, style: style,
            placement: placement, isHidden: isHidden, onReselect: onReselect
        ))
    }
}

private struct FloatingTabBarModifier<ID: Hashable>: ViewModifier {
    @Binding var selection: ID
    let tabs: [FloatingTabItem<ID>]
    let scrollState: TabBarScrollState?
    let style: FloatingTabBarStyle
    let placement: FloatingTabBarPlacement?
    let isHidden: Bool
    let onReselect: ((ID) -> Void)?

    /// Kept in `State`, not `StateObject`: only the bar redraws when it changes.
    @State private var ownScrollState = TabBarScrollState()
    @State private var room: TabBarRoom?
    @State private var safeAreaLink = TabBarSafeAreaLink()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let scrollState = scrollState ?? ownScrollState
        let insets = room?.insets ?? EdgeInsets()
        // This reader sees the keyboard, so the content never leaves room for the
        // keyboard and the bar behind it at the same time.
        GeometryReader { proxy in
            TabBarContentLayout(link: safeAreaLink) { content }
                .environment(\.tabBarScrollState, scrollState)
                .modifier(AddedSafeArea(insets: insets.beyond(proxy.safeAreaInsets)))
        }
        .background {
            TabBarSafeAreaForwarder(link: safeAreaLink, insets: insets)
                .ignoresSafeArea()
        }
        .overlay {
            PlacedTabBar(
                selection: $selection, tabs: tabs, scrollState: scrollState, style: style,
                requestedPlacement: placement, isHidden: isHidden, onReselect: onReselect
            )
        }
        .onPreferenceChange(TabBarRoomKey.self) { next in
            // The content moves along with a bar that the app sends elsewhere.
            // Everything else that changes the room brings its own animation.
            let isMoving = room.map { $0.placement != next.placement || $0.isHidden != next.isHidden } ?? false
            withAnimation(isMoving && !reduceMotion ? style.placementAnimation : nil) { room = next }
        }
    }
}

/// Puts the bar where the device wants it.
private struct PlacedTabBar<ID: Hashable>: View {
    @Binding var selection: ID
    let tabs: [FloatingTabItem<ID>]
    @ObservedObject var scrollState: TabBarScrollState
    let style: FloatingTabBarStyle
    let requestedPlacement: FloatingTabBarPlacement?
    let isHidden: Bool
    let onReselect: ((ID) -> Void)?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    var body: some View {
        TabBarSurroundingsReader { surroundings in
            let shown = position(in: surroundings)
            let position = isHidden ? shown.outside(surroundings.size) : shown
            TabBarPositionLayout(position: position) {
                TabBarSurface(
                    selection: $selection,
                    tabs: tabs,
                    style: style,
                    placement: position.placement,
                    stripLength: position.isInStrip ? position.maxLength : nil,
                    isCompact: scrollState.isCompact,
                    onReselect: onReselect
                )
                .accessibilityHidden(isHidden)
            }
            // A turning or resizing window brings its own animation. Another one on
            // top would let the bar trail behind the edges.
            .animation(placementAnimation, value: requestedPlacement)
            .animation(placementAnimation, value: isHidden)
            .animation(placementAnimation, value: surroundings.folds.isEmpty)
            .preference(
                key: TabBarRoomKey.self,
                value: TabBarRoom(
                    insets: position.contentInsets, placement: requestedPlacement, isHidden: isHidden
                )
            )
        }
        .modifier(ExpandsOnSelection(selection: selection, scrollState: scrollState))
    }

    private var placementAnimation: Animation? { reduceMotion ? nil : style.placementAnimation }

    private func position(in surroundings: TabBarSurroundings) -> TabBarPosition {
        let placement = requestedPlacement ?? TabBarPosition.automaticPlacement(
            stripEdge: surroundings.stripEdge, isCompactHeight: verticalSizeClass == .compact
        )
        func metrics(isInStrip: Bool, isExpanded: Bool) -> TabBarMetrics {
            TabBarMetrics(
                isVertical: placement.isVertical,
                stripLength: isInStrip ? surroundings.size.height : nil, isExpanded: isExpanded,
                showsTitles: style.showsTitles, iconSize: style.iconSize, tabCount: tabs.count
            )
        }
        let rim = style.usesNativeGlass ? .zero : TabBarSurfacePadding.size(isVertical: placement.isVertical)
        let padding = CGSize(width: 2 * rim.width, height: 2 * rim.height)
        func stripThickness(isHeld: Bool) -> CGFloat {
            metrics(isInStrip: true, isExpanded: isHeld).thickness(iconSize: style.iconSize) + padding.width
        }
        let expanded = metrics(isInStrip: false, isExpanded: true)
        return TabBarPosition.solve(
            placement: placement,
            length: expanded.length(tabCount: tabs.count) + (placement.isVertical ? padding.height : padding.width),
            thickness: expanded.thickness(iconSize: style.iconSize) + (placement.isVertical ? padding.width : padding.height),
            stripThickness: (stripThickness(isHeld: false), stripThickness(isHeld: true)),
            in: surroundings
        )
    }
}

/// Extends the content's safe area. All three insets always exist, so a new
/// placement never rebuilds the content.
private struct AddedSafeArea: ViewModifier {
    let insets: EdgeInsets

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: insets.bottom) }
            .safeAreaInset(edge: .leading, spacing: 0) { Color.clear.frame(width: insets.leading) }
            .safeAreaInset(edge: .trailing, spacing: 0) { Color.clear.frame(width: insets.trailing) }
    }
}

/// The room the content leaves for the bar.
private struct TabBarRoom: Equatable {
    var insets = EdgeInsets()
    /// What the app asked for.
    var placement: FloatingTabBarPlacement?
    var isHidden = false
}

private struct TabBarRoomKey: PreferenceKey {
    static var defaultValue: TabBarRoom { TabBarRoom() }
    static func reduce(value: inout TabBarRoom, nextValue: () -> TabBarRoom) {
        let next = nextValue()
        if next != defaultValue { value = next }
    }
}

private extension EdgeInsets {
    /// What is left of these insets once `existing` ones are in place.
    func beyond(_ existing: EdgeInsets) -> EdgeInsets {
        EdgeInsets(
            top: 0,
            leading: max(leading - existing.leading, 0),
            bottom: max(bottom - existing.bottom, 0),
            trailing: max(trailing - existing.trailing, 0)
        )
    }
}
