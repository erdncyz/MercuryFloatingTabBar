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

    private var compactsOnNextDownwardScroll: Bool = false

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

        if isBottomAnchorVisible {
            setCompact(false)
            return
        }

        if offset <= expandThreshold {
            compactsOnNextDownwardScroll = false
            setCompact(false)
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

    func setBottomAnchorVisible(_ isVisible: Bool) {
        guard isBottomAnchorVisible != isVisible else { return }
        isBottomAnchorVisible = isVisible
        isAtScrollBottom = isVisible

        if isVisible {
            compactsOnNextDownwardScroll = false
            setCompact(false)
        } else {
            compactsOnNextDownwardScroll = true
        }
    }

    private func setCompact(_ compact: Bool) {
        guard compact != isCompact else { return }
        upwardTravel = 0
        downwardTravel = 0
        isCompact = compact
    }
}

public extension View {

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

    @ViewBuilder
    func minimizesTabBar(_ state: TabBarScrollState) -> some View {
        if #available(iOS 18.0, *) {
            self.onScrollGeometryChange(for: CGFloat.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top
            } action: { _, newValue in
                state.update(offset: newValue)
            }
        } else {
            self
        }
    }
}
