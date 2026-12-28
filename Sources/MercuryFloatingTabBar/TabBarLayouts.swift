import SwiftUI

// None of these layouts has animatable data on purpose. SwiftUI then lays a new
// state out once and only moves the finished views, instead of measuring every
// title again in every frame of the animation.

/// Places the tabs in equal cells, like the segments of the native control.
struct TabBarCellsLayout: Layout {
    let metrics: TabBarMetrics
    /// How much the bar's round ends take from the first and last title of a
    /// horizontal bar.
    let endInset: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let ideal = metrics.length(tabCount: subviews.count)
        let length = min(ideal, max((metrics.isVertical ? proposal.height : proposal.width) ?? ideal, 0))
        let thickness = metrics.thickness ?? (subviews.indices
            .map { subviews[$0].sizeThatFits(labelProposal($0, of: subviews.count, in: proposal)).height }
            .max() ?? 0) + 2 * metrics.labelPadding
        return metrics.isVertical
            ? CGSize(width: thickness, height: length)
            : CGSize(width: length, height: thickness)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        for (index, subview) in subviews.enumerated() {
            subview.place(
                at: metrics.cellCenter(index, of: subviews.count, in: bounds),
                anchor: .center,
                proposal: labelProposal(index, of: subviews.count, in: proposal)
            )
        }
    }

    private func labelProposal(_ index: Int, of count: Int, in proposal: ProposedViewSize) -> ProposedViewSize {
        var width = metrics.titleWidth
        if !metrics.isVertical {
            if let room = proposal.width {
                width = min(width, room / CGFloat(count) - TabBarMetrics.titleMargin)
            }
            if index == 0 || index == count - 1 { width -= endInset }
        }
        return ProposedViewSize(width: max(width, 0), height: nil)
    }
}

/// Stacks a tab's icon and title. In the compact state only the icon counts for
/// the height, and the fading title keeps its place below it without being cut off.
struct TabBarLabelLayout: Layout {
    let showsTitle: Bool
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        guard let icon = subviews.first?.sizeThatFits(.unspecified) else { return .zero }
        guard subviews.count > 1 else { return icon }
        let title = subviews[1].sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        // The width counts the title in both states. Otherwise the icon would
        // have to move inside the label while the label moves inside the bar.
        return CGSize(
            width: max(icon.width, title.width),
            height: showsTitle ? icon.height + spacing + title.height : icon.height
        )
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        guard let icon = subviews.first else { return }
        let iconSize = icon.sizeThatFits(.unspecified)
        icon.place(at: CGPoint(x: bounds.midX, y: bounds.minY), anchor: .top, proposal: ProposedViewSize(iconSize))
        guard subviews.count > 1 else { return }
        subviews[1].place(
            at: CGPoint(x: bounds.midX, y: bounds.minY + iconSize.height + spacing),
            anchor: .top,
            proposal: ProposedViewSize(width: proposal.width, height: nil)
        )
    }
}

/// Pins the bar to the place `TabBarPosition` found for it.
struct TabBarPositionLayout: Layout {
    let position: TabBarPosition

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        let isVertical = position.placement.isVertical
        for subview in subviews {
            subview.place(
                at: CGPoint(x: bounds.minX + position.point.x, y: bounds.minY + position.point.y),
                anchor: position.anchor,
                proposal: ProposedViewSize(
                    width: isVertical ? nil : position.maxLength,
                    height: isVertical ? position.maxLength : nil
                )
            )
        }
    }
}

private extension TabBarMetrics {
    func cellCenter(_ index: Int, of count: Int, in bounds: CGRect) -> CGPoint {
        let fraction = (CGFloat(index) + 0.5) / CGFloat(max(count, 1))
        return isVertical
            ? CGPoint(x: bounds.midX, y: bounds.minY + bounds.height * fraction)
            : CGPoint(x: bounds.minX + bounds.width * fraction, y: bounds.midY)
    }
}
