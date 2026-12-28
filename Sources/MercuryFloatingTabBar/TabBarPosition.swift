import SwiftUI

/// What the bar has to work around in its window.
///
/// Horizontal values count from the leading edge, like SwiftUI's layout, so
/// right-to-left interfaces need no special case.
struct TabBarSurroundings: Equatable {
    /// The whole window, including the safe areas.
    var size: CGSize
    /// The window's own insets. The keyboard is never part of them.
    var safeArea = EdgeInsets()
    /// The edge where the system stacks its bars vertically (iPhone Duo).
    var stripEdge: HorizontalEdge?
    /// Camera and status areas, or `nil` before iOS 27.1, which can't report them.
    var occlusions: [CGRect]?
    /// The fold, while the device is partly folded.
    var folds: [CGRect] = []
    /// How far navigation bar buttons reach down in the corners, where they don't make
    /// room for a bar on the side.
    var cornerButtonsHeight: CGFloat = 0
}

/// Where the bar goes, and how much room the content has to leave for it.
struct TabBarPosition: Equatable {
    var placement: FloatingTabBarPlacement
    /// The bar sits in the system's bar strip, beside the content.
    var isInStrip = false
    /// The point of the bar that is pinned to `point`.
    var anchor: UnitPoint
    var point: CGPoint
    /// The room along the bar's long axis.
    var maxLength: CGFloat
    /// How far the content stays away from the window's physical edges.
    var contentInsets = EdgeInsets()
}

extension TabBarPosition {
    /// The smallest distance to a window edge.
    static let edgeGap: CGFloat = 20
    /// The room beside a bottom bar that is as wide as its window allows.
    static let sideMargin: CGFloat = 16
    /// The distance between the bar and the content next to it.
    static let contentGap: CGFloat = 8
    /// Measured from the system tab bar on iPhone Duo.
    static let stripEndGap: CGFloat = 24
    static let stripContentGap: CGFloat = 12
    /// What a held bar in the strip leaves to the screen edge.
    static let heldStripGap: CGFloat = 10

    /// The placement to use when the app doesn't ask for a specific one.
    static func automaticPlacement(
        stripEdge: HorizontalEdge?, isCompactHeight: Bool
    ) -> FloatingTabBarPlacement {
        switch stripEdge {
        case .leading: return .leading
        case .trailing: return .trailing
        case nil: return isCompactHeight ? .trailing : .bottom
        }
    }

    /// - Parameters:
    ///   - length: The expanded bar's size along its long axis.
    ///   - thickness: The expanded bar's size across it.
    ///   - stripThickness: The bar's width in the system's strip, at rest and
    ///     while it is held.
    static func solve(
        placement: FloatingTabBarPlacement,
        length: CGFloat,
        thickness: CGFloat,
        stripThickness: (resting: CGFloat, held: CGFloat),
        in surroundings: TabBarSurroundings
    ) -> TabBarPosition {
        switch placement {
        case .bottom:
            return bottom(length: length, thickness: thickness, in: surroundings)
        case .leading, .trailing:
            let edge: HorizontalEdge = placement == .leading ? .leading : .trailing
            return edge == surroundings.stripEdge
                ? strip(edge, placement: placement, thickness: stripThickness, in: surroundings)
                : side(edge, placement: placement, length: length, thickness: thickness, in: surroundings)
        }
    }

    /// The way out of the window for a hidden bar: straight across its own edge.
    func outside(_ size: CGSize) -> TabBarPosition {
        var position = self
        position.contentInsets = EdgeInsets()
        // Shadow and glass reach a little further than the bar.
        let margin = 2 * Self.edgeGap
        switch placement {
        case .bottom:
            position.anchor.y = 0
            position.point.y = size.height + margin
        case .leading:
            position.anchor.x = 1
            position.point.x = -margin
        case .trailing:
            position.anchor.x = 0
            position.point.x = size.width + margin
        }
        return position
    }

    private static func bottom(
        length: CGFloat, thickness: CGFloat, in surroundings: TabBarSurroundings
    ) -> TabBarPosition {
        let gap = max(surroundings.safeArea.bottom, edgeGap)
        let content = FreeRange(
            surroundings.safeArea.leading + sideMargin,
            surroundings.size.width - surroundings.safeArea.trailing - sideMargin
        )
        let free = content.around(
            content.middle, length: length,
            avoiding: surroundings.folds.filter { $0.maxY > surroundings.size.height - gap - thickness }
                .map { FreeRange($0.minX, $0.maxX) }
        )
        var insets = EdgeInsets()
        insets.bottom = gap + thickness + contentGap
        return TabBarPosition(
            placement: .bottom,
            anchor: .bottom,
            point: CGPoint(
                x: free.center(for: length, near: content.middle),
                y: surroundings.size.height - gap
            ),
            maxLength: free.length,
            contentInsets: insets
        )
    }

    /// Beside the content, centered on the window rather than on the safe area,
    /// whose midpoint moves with unequal top and bottom insets.
    private static func side(
        _ edge: HorizontalEdge, placement: FloatingTabBarPlacement,
        length: CGFloat, thickness: CGFloat, in surroundings: TabBarSurroundings
    ) -> TabBarPosition {
        let size = surroundings.size
        let inset = edge == .leading ? surroundings.safeArea.leading : surroundings.safeArea.trailing
        var gap = max(surroundings.safeArea.bottom, edgeGap)
        let column = CGRect(
            x: edge == .leading ? 0 : size.width - gap - thickness, y: 0,
            width: gap + thickness, height: size.height
        )
        // The safe area is as wide on the side without the camera, so only give
        // the space up where something is really there.
        let isBlocked = surroundings.occlusions.map { $0.contains { $0.intersects(column) } } ?? (inset > 0)
        if isBlocked { gap = max(gap, inset) }

        let corner = surroundings.cornerButtonsHeight
        let window = FreeRange(
            max(surroundings.safeArea.top, edgeGap, corner > 0 ? corner + contentGap : 0),
            size.height - max(surroundings.safeArea.bottom, edgeGap)
        )
        // Below the fold, because a partly folded iPhone stands on its lower half.
        let free = window.last(
            length: length,
            avoiding: surroundings.folds.filter { $0.intersects(column) }.map { FreeRange($0.minY, $0.maxY) }
        )
        var insets = EdgeInsets()
        if edge == .leading {
            insets.leading = gap + thickness + contentGap
        } else {
            insets.trailing = gap + thickness + contentGap
        }
        return TabBarPosition(
            placement: placement,
            anchor: edge == .leading ? .leading : .trailing,
            point: CGPoint(
                x: edge == .leading ? gap : size.width - gap,
                y: free.center(for: length, near: size.height / 2)
            ),
            maxLength: free.length,
            contentInsets: insets
        )
    }

    /// In the system's own strip, where the content never goes.
    private static func strip(
        _ edge: HorizontalEdge, placement: FloatingTabBarPlacement,
        thickness: (resting: CGFloat, held: CGFloat), in surroundings: TabBarSurroundings
    ) -> TabBarPosition {
        let size = surroundings.size
        let width = edge == .leading ? surroundings.safeArea.leading : surroundings.safeArea.trailing
        let center = max(width - stripContentGap - thickness.resting / 2, thickness.resting / 2)
        // A held bar grows toward the content rather than toward the screen edge.
        let growth = max(thickness.held - thickness.resting, 1)
        let outward = min(max((center - thickness.resting / 2 - heldStripGap) / growth, 0), 0.36)
        let anchor = UnitPoint(x: edge == .leading ? outward : 1 - outward, y: 1)
        let offset = (anchor.x - 0.5) * thickness.resting
        let strip = CGRect(
            x: edge == .leading ? 0 : size.width - width, y: 0, width: width, height: size.height
        )
        let free = FreeRange(stripEndGap, size.height - stripEndGap).longest(
            avoiding: ((surroundings.occlusions ?? []) + surroundings.folds)
                .filter { $0.intersects(strip) }.map { FreeRange($0.minY, $0.maxY) }
        )
        return TabBarPosition(
            placement: placement,
            isInStrip: true,
            anchor: anchor,
            point: CGPoint(x: (edge == .leading ? center : size.width - center) + offset, y: free.upper),
            maxLength: free.length
        )
    }
}

/// A stretch along one axis.
private struct FreeRange {
    let lower: CGFloat
    let upper: CGFloat

    init(_ lower: CGFloat, _ upper: CGFloat) {
        self.lower = lower
        self.upper = max(lower, upper)
    }

    var length: CGFloat { upper - lower }
    var middle: CGFloat { (lower + upper) / 2 }

    /// The parts of this range that nothing in `blocked` covers.
    private func parts(avoiding blocked: [FreeRange]) -> [FreeRange] {
        blocked.reduce([self]) { parts, block in
            parts.flatMap { part -> [FreeRange] in
                guard block.lower < part.upper, block.upper > part.lower else { return [part] }
                return [FreeRange(part.lower, block.lower), FreeRange(block.upper, part.upper)]
                    .filter { $0.length > 0 }
            }
        }
    }

    func longest(avoiding blocked: [FreeRange]) -> FreeRange {
        parts(avoiding: blocked).max { $0.length < $1.length } ?? self
    }

    /// The last part that has room for `length`, or the longest one.
    func last(length: CGFloat, avoiding blocked: [FreeRange]) -> FreeRange {
        parts(avoiding: blocked).last { $0.length >= length } ?? longest(avoiding: blocked)
    }

    /// The part nearest to `point` that has room for `length`, or the longest one.
    func around(_ point: CGFloat, length: CGFloat, avoiding blocked: [FreeRange]) -> FreeRange {
        let roomy = parts(avoiding: blocked).filter { $0.length >= length }
        return roomy.min {
            abs($0.center(for: length, near: point) - point) < abs($1.center(for: length, near: point) - point)
        } ?? longest(avoiding: blocked)
    }

    /// The center of a bar of `length` inside this range, as close to `point` as it fits.
    func center(for length: CGFloat, near point: CGFloat) -> CGFloat {
        guard length < self.length else { return middle }
        return min(max(point, lower + length / 2), upper - length / 2)
    }
}
