import SwiftUI

/// The bar's orientation and the alignment to use in its parent container.
public enum FloatingTabBarPlacement: String, CaseIterable, Sendable {
    case bottom
    /// The leading edge (left in left-to-right interfaces).
    case leading
    /// The trailing edge (right in left-to-right interfaces).
    case trailing

    public var alignment: Alignment {
        switch self {
        case .bottom: return .bottom
        case .leading: return .leading
        case .trailing: return .trailing
        }
    }

    public var isVertical: Bool { self != .bottom }
}
