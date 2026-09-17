import CoreGraphics

/// Resolves dragging using measured cells, including unequal widths and RTL layouts.
enum TabBarDragGeometry {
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
