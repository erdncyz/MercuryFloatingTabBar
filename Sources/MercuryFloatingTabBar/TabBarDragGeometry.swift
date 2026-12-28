import CoreGraphics

/// Resolves dragging using measured cells, including unequal widths and RTL layouts.
enum TabBarDragGeometry {
    /// Equal cells in physical coordinates, in the order of the tabs.
    static func cellFrames(count: Int, in bounds: CGRect, vertical: Bool, rightToLeft: Bool) -> [CGRect] {
        let size = vertical
            ? CGSize(width: bounds.width, height: bounds.height / CGFloat(max(count, 1)))
            : CGSize(width: bounds.width / CGFloat(max(count, 1)), height: bounds.height)
        return (0..<count).map { index in
            let place = CGFloat(rightToLeft && !vertical ? count - 1 - index : index)
            return CGRect(
                origin: CGPoint(
                    x: bounds.minX + (vertical ? 0 : place * size.width),
                    y: bounds.minY + (vertical ? place * size.height : 0)
                ),
                size: size
            )
        }
    }

    static func offset(
        translation: CGSize,
        origin: CGRect,
        frames: [CGRect],
        vertical: Bool
    ) -> CGSize {
        let centers = frames.map { vertical ? $0.midY : $0.midX }
        guard let lower = centers.min(), let upper = centers.max() else { return .zero }
        let start = vertical ? origin.midY : origin.midX
        let travel = vertical ? translation.height : translation.width
        let delta = min(max(start + travel, lower), upper) - start
        return vertical ? CGSize(width: 0, height: delta) : CGSize(width: delta, height: 0)
    }

    static func nearestIndex(to point: CGPoint, frames: [CGRect], vertical: Bool) -> Int? {
        frames.indices.min {
            let first = vertical ? frames[$0].midY - point.y : frames[$0].midX - point.x
            let second = vertical ? frames[$1].midY - point.y : frames[$1].midX - point.x
            return abs(first) < abs(second)
        }
    }
}
