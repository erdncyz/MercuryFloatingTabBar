//
//  TabBarScrollState.swift
//  MercuryFloatingTabBar
//

import SwiftUI
import Combine


public final class TabBarScrollState: ObservableObject {

    @Published public private(set) var isCompact: Bool = false

    private let expandThreshold: CGFloat

    private let collapseThreshold: CGFloat

    public init(expandThreshold: CGFloat = 4, collapseThreshold: CGFloat = 24) {
        self.expandThreshold = expandThreshold
        self.collapseThreshold = collapseThreshold
    }

    public func update(offset: CGFloat) {
        let shouldCompact = isCompact ? offset > expandThreshold : offset > collapseThreshold
        guard shouldCompact != isCompact else { return }
        isCompact = shouldCompact
    }
}

public extension View {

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
