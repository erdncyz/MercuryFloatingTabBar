import SwiftUI
import UIKit

/// Moves the selection with the finger where the native lens isn't available:
/// before iOS 26, and when the app turns Liquid Glass off.
struct MaterialTabSelection: UIViewRepresentable {
    let tabs: [TabLargeContent]
    let selectedIndex: Int?
    let isVertical: Bool
    let isRightToLeft: Bool
    let isEnabled: Bool
    /// How far this view reaches beyond the tabs, up to the edge of the bar.
    let rim: CGSize
    /// Brings the indicator to the finger, and to its new tab afterwards.
    let animation: Animation?
    @Binding var press: TabBarPress?
    let onSelect: (Int) -> Void
    let onReselect: (Int) -> Void

    func makeUIView(context: Context) -> TabTouchView { TabTouchView() }

    func updateUIView(_ view: TabTouchView, context: Context) {
        view.tabCount = tabs.count
        view.selectedIndex = selectedIndex
        view.isVertical = isVertical
        view.isRightToLeft = isRightToLeft
        view.rim = rim
        view.isEnabled = isEnabled

        view.tracker.onPress = { next in
            // The indicator glides to the finger, then stays right below it.
            withAnimation(press == nil || next == nil ? animation : nil) { press = next }
        }
        view.tracker.onSelect = onSelect
        view.tracker.onReselect = onReselect
        view.largeContentViewer.tabs = isEnabled ? tabs : []
        view.largeContentViewer.onSelect = onSelect
    }
}

final class TabTouchView: UIView {
    let tracker = TabPressTracker()
    let largeContentViewer = TabLargeContentViewer()

    var tabCount = 0
    var selectedIndex: Int?
    var isVertical = false
    var isRightToLeft = false
    /// The nearest tab also takes the touches beside it.
    var rim = CGSize.zero
    var isEnabled = true

    private var start = CGPoint.zero

    override init(frame: CGRect) {
        super.init(frame: frame)
        largeContentViewer.index = { [weak self] in self?.index(at: $0) }
        largeContentViewer.attach(to: self)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
        guard isEnabled, recognizer.view !== self else {
            return super.gestureRecognizerShouldBegin(recognizer)
        }
        return recognizer.mayTakeOver(
            from: self, touchedAt: tracker.press == nil ? nil : start, isVertical: isVertical
        )
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isEnabled, let touch = touches.first else { return }
        start = touch.location(in: self)
        guard let press = press(at: start) else { return }
        tracker.begin(on: press.index, drag: press.drag, selectedIndex: selectedIndex)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let press = press(at: touch.location(in: self)) else { return }
        tracker.move(to: press.index, drag: press.drag)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        tracker.end(on: press(at: touch.location(in: self))?.index)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        tracker.cancel()
    }

    /// The finger drags the indicator from the first tab it touched. The tab under the
    /// indicator counts, not the one under the finger.
    private func press(at point: CGPoint) -> TabBarPress? {
        let frames = cellFrames
        guard let first = index(at: start) else { return nil }
        let offset = TabBarDragGeometry.offset(
            translation: CGSize(width: point.x - start.x, height: point.y - start.y),
            origin: frames[first], frames: frames, vertical: isVertical
        )
        let center = CGPoint(x: frames[first].midX + offset.width, y: frames[first].midY + offset.height)
        guard let index = index(at: center) else { return nil }
        return TabBarPress(index: index, drag: .init(firstIndex: first, offset: offset))
    }

    func index(at point: CGPoint) -> Int? {
        TabBarDragGeometry.nearestIndex(to: point, frames: cellFrames, vertical: isVertical)
    }

    private var cellFrames: [CGRect] {
        TabBarDragGeometry.cellFrames(
            count: tabCount, in: bounds.insetBy(dx: rim.width, dy: rim.height),
            vertical: isVertical, rightToLeft: isRightToLeft
        )
    }
}
