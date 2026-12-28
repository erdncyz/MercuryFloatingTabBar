import SwiftUI

/// The mark behind the selected tab.
///
/// Its size only ever changes together with the bar, and the way to another tab is a
/// separate step on top. If one animation did both, a mark on its way to a tab would
/// get ahead of a resizing bar and stick out.
struct TabBarIndicator: View {
    let index: Int
    let tabCount: Int
    let isVertical: Bool
    let isRightToLeft: Bool
    /// The distance to the edges of the tab's cell.
    let inset: CGFloat
    let color: Color
    let isVisible: Bool
    let fade: Animation?
    /// How far a finger has dragged the mark away from its tab.
    let dragOffset: CGSize

    var body: some View {
        FirstCellLayout(columns: isVertical ? 1 : tabCount, rows: isVertical ? tabCount : 1) {
            Capsule().fill(color)
                .modifier(TabBarFade(isVisible: isVisible, animation: fade))
                .padding(inset)
                .modifier(TabBarIndicatorStep(
                    index: index, tabCount: tabCount, isVertical: isVertical, isRightToLeft: isRightToLeft
                ))
        }
        .offset(dragOffset)
        // Tabs count from the left here, like the finger that moves the mark.
        .environment(\.layoutDirection, .leftToRight)
    }
}

/// Moves the mark from the first cell to the one of its tab.
struct TabBarIndicatorStep: GeometryEffect {
    /// In cells, and fractional on the way.
    var animatableData: AnimatablePair<CGFloat, CGFloat>

    init(index: Int, tabCount: Int, isVertical: Bool, isRightToLeft: Bool) {
        let column = isRightToLeft ? tabCount - 1 - index : index
        animatableData = AnimatablePair(isVertical ? 0 : CGFloat(column), isVertical ? CGFloat(index) : 0)
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(
            translationX: animatableData.first * size.width, y: animatableData.second * size.height
        ))
    }
}

/// Gives its content the first cell of the bar.
private struct FirstCellLayout: Layout {
    let columns: Int
    let rows: Int

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        let cell = ProposedViewSize(
            width: bounds.width / CGFloat(max(columns, 1)), height: bounds.height / CGFloat(max(rows, 1))
        )
        for subview in subviews { subview.place(at: bounds.origin, proposal: cell) }
    }
}

/// Fades a view without touching the animation of its size and position.
private struct TabBarFade: ViewModifier {
    let isVisible: Bool
    let animation: Animation?

    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content.animation(animation) { $0.opacity(isVisible ? 1 : 0) }
        } else {
            content.opacity(isVisible ? 1 : 0)
        }
    }
}
