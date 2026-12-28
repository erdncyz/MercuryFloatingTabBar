import UIKit

/// A finger on the bar.
struct TabBarPress: Equatable {
    /// The tab the finger would select.
    var index: Int
    /// How the indicator follows the finger. The native lens does that by itself.
    var drag: Drag?
    /// The finger has rested on the bar for a moment.
    var isHeld = false

    struct Drag: Equatable {
        /// The tab the finger first touched.
        var firstIndex: Int
        /// How far the finger has moved from there.
        var offset: CGSize
    }
}

/// Turns the touches on the bar into presses and selections.
@MainActor
final class TabPressTracker {
    var onPress: (TabBarPress?) -> Void = { _ in }
    var onSelect: (Int) -> Void = { _ in }
    /// The selected tab was tapped again.
    var onReselect: (Int) -> Void = { _ in }

    /// How long a finger has to rest before the strip shows its titles.
    private static let holdDelay: Duration = .milliseconds(250)

    private(set) var press: TabBarPress? {
        didSet { if press != oldValue { onPress(press) } }
    }
    private var selectedIndex: Int?
    private var hasLeftFirstTab = false
    private var holdTask: Task<Void, Never>?

    func begin(on index: Int, drag: TabBarPress.Drag? = nil, selectedIndex: Int?) {
        self.selectedIndex = selectedIndex
        hasLeftFirstTab = false
        press = TabBarPress(index: index, drag: drag)
        holdTask?.cancel()
        holdTask = Task { [weak self] in
            try? await Task.sleep(for: Self.holdDelay)
            if !Task.isCancelled { self?.press?.isHeld = true }
        }
    }

    func move(to index: Int, drag: TabBarPress.Drag? = nil) {
        guard var press else { return }
        if press.index != index { hasLeftFirstTab = true }
        press.index = index
        press.drag = drag
        self.press = press
    }

    func end(on index: Int?) {
        guard let press else { return }
        if let index {
            if index != selectedIndex {
                onSelect(index)
            } else if !hasLeftFirstTab, press.index == index {
                onReselect(index)
            }
        }
        cancel()
    }

    func cancel() {
        holdTask?.cancel()
        holdTask = nil
        press = nil
    }
}

extension UIGestureRecognizer {
    /// Whether this gesture of a view around the bar may take over a touch on the bar.
    ///
    /// A tap that hides the keyboard, for example, would otherwise swallow the taps on
    /// the tabs. Only a drag across the bar isn't meant for the bar: it may close a sheet.
    ///
    /// - Parameter start: Where the finger touched the bar, if the bar knows it already.
    @MainActor
    func mayTakeOver(from bar: UIView, touchedAt start: CGPoint?, isVertical: Bool) -> Bool {
        // A pointer above the bar doesn't touch it.
        if self is UIHoverGestureRecognizer { return true }
        let way: CGPoint
        if let pan = self as? UIPanGestureRecognizer {
            way = pan.translation(in: bar)
        } else if let start {
            // SwiftUI recognizes taps and drags alike with a class of its own.
            let point = location(in: bar)
            way = CGPoint(x: point.x - start.x, y: point.y - start.y)
            // The finger of a tap doesn't rest exactly either.
            guard hypot(way.x, way.y) >= 8 else { return false }
        } else {
            return false
        }
        return isVertical ? abs(way.x) > abs(way.y) : abs(way.y) > abs(way.x)
    }
}
