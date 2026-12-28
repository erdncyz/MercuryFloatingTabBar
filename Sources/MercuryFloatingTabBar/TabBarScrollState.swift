//
//  TabBarScrollState.swift
//  MercuryFloatingTabBar
//

import SwiftUI
import Combine


public final class TabBarScrollState: ObservableObject {

    @Published public private(set) var isCompact: Bool = false

    @Published public private(set) var isAtScrollBottom: Bool = false

    private let expandThreshold: CGFloat

    private let collapseThreshold: CGFloat

    private let upwardExpansionDistance: CGFloat

    private var lastOffset: CGFloat?

    private var upwardTravel: CGFloat = 0

    private var downwardTravel: CGFloat = 0

    private var isBottomAnchorVisible: Bool = false

    private var isBottomReached: Bool = false

    private var isAtBottom: Bool { isBottomAnchorVisible || isBottomReached }

    private var compactsOnNextDownwardScroll: Bool = false

    /// The scroll view that reported last.
    private var source: UUID?

    public init(
        expandThreshold: CGFloat = 4,
        collapseThreshold: CGFloat = 24,
        upwardExpansionDistance: CGFloat = 6
    ) {
        self.expandThreshold = expandThreshold
        self.collapseThreshold = collapseThreshold
        self.upwardExpansionDistance = max(0, upwardExpansionDistance)
    }

    public func update(offset: CGFloat) {
        defer { lastOffset = offset }

        if isAtBottom {
            setCompact(false)
            return
        }

        if offset <= expandThreshold {
            expand()
            return
        }

        guard let lastOffset else {
            self.lastOffset = offset
            downwardTravel = max(0, offset)
            if downwardTravel >= collapseThreshold {
                setCompact(true)
            }
            return
        }

        let delta = offset - lastOffset
        if delta < 0 {
            downwardTravel = 0
            upwardTravel += -delta
            if isCompact, upwardTravel >= upwardExpansionDistance {
                setCompact(false)
            }
        } else if delta > 0 {
            upwardTravel = 0
            if compactsOnNextDownwardScroll {
                compactsOnNextDownwardScroll = false
                setCompact(true)
            } else {
                downwardTravel += delta
                if !isCompact, downwardTravel >= collapseThreshold {
                    setCompact(true)
                }
            }
        }
    }

    /// Handles a position reported by `minimizesTabBar`.
    func update(_ position: TabBarScrollPosition, from source: UUID) {
        // Rubber-banding is not scrolling.
        let offset = min(max(position.offset, 0), position.maxOffset)
        let distanceToBottom = position.maxOffset - offset

        // Every scroll view has its own offset. Moving on to another one starts
        // over instead of counting the difference as scrolling.
        if let previous = self.source, previous != source {
            lastOffset = offset
            upwardTravel = 0
            downwardTravel = 0
        }
        self.source = source

        isBottomReached = position.maxOffset > 0 && distanceToBottom < 1
        publishBottom()

        // A bar that is about to expand at the bottom doesn't need to collapse first.
        if !isCompact, !isAtBottom, distanceToBottom < 2 * collapseThreshold {
            lastOffset = offset
            downwardTravel = 0
            return
        }
        update(offset: offset)
    }

    /// Shows the whole bar again, and only counts what is scrolled from now on.
    func expand() {
        compactsOnNextDownwardScroll = false
        setCompact(false)
        upwardTravel = 0
        downwardTravel = 0
    }

    func setBottomAnchorVisible(_ isVisible: Bool) {
        guard isBottomAnchorVisible != isVisible else { return }
        isBottomAnchorVisible = isVisible
        publishBottom()

        if isVisible {
            expand()
        } else {
            compactsOnNextDownwardScroll = true
        }
    }

    private func publishBottom() {
        if isAtScrollBottom != isAtBottom { isAtScrollBottom = isAtBottom }
    }

    private func setCompact(_ compact: Bool) {
        guard compact != isCompact else { return }
        upwardTravel = 0
        downwardTravel = 0
        isCompact = compact
    }
}

/// Where a scroll view is, measured from the top of its content.
struct TabBarScrollPosition: Equatable {
    var offset: CGFloat
    /// The offset at the end of the content, or 0 when everything fits.
    var maxOffset: CGFloat
}

public extension View {

    /// Keeps the bar expanded while this view is visible.
    ///
    /// Only needed to expand the bar before the end of the content. A scroll view
    /// with `minimizesTabBar` already notices when it reaches its end.
    @ViewBuilder
    func tabBarBottomAnchor(_ state: TabBarScrollState) -> some View {
        if #available(iOS 18.0, *) {
            self
                .onDisappear {
                    state.setBottomAnchorVisible(false)
                }
                .onScrollVisibilityChange(threshold: 0.5) { isVisible in
                    state.setBottomAnchorVisible(isVisible)
                }
        } else {
            self
        }
    }

    /// Makes the bar compact while people scroll this scroll view down.
    /// Requires iOS 18; on earlier versions the bar stays expanded.
    func minimizesTabBar(_ state: TabBarScrollState) -> some View {
        modifier(MinimizesTabBar(state: state))
    }

    /// Makes the bar added with `floatingTabBar` compact while people scroll this
    /// scroll view down. Requires iOS 18; on earlier versions the bar stays expanded.
    func minimizesTabBar() -> some View {
        modifier(MinimizesTabBar(state: nil))
    }
}

private struct MinimizesTabBar: ViewModifier {
    let state: TabBarScrollState?
    @Environment(\.tabBarScrollState) private var environmentState
    @State private var source = UUID()

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            let state = state ?? environmentState
            content.onScrollGeometryChange(for: TabBarScrollPosition.self) { geometry in
                TabBarScrollPosition(
                    offset: geometry.contentOffset.y + geometry.contentInsets.top,
                    maxOffset: max(
                        geometry.contentSize.height + geometry.contentInsets.top
                            + geometry.contentInsets.bottom - geometry.containerSize.height,
                        0
                    )
                )
            } action: { _, position in
                state?.update(position, from: source)
            }
        } else {
            content
        }
    }
}

private struct TabBarScrollStateKey: EnvironmentKey {
    static var defaultValue: TabBarScrollState? { nil }
}

extension EnvironmentValues {
    var tabBarScrollState: TabBarScrollState? {
        get { self[TabBarScrollStateKey.self] }
        set { self[TabBarScrollStateKey.self] = newValue }
    }
}
