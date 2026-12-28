import SwiftUI
import UIKit

/// The native Liquid Glass lens, taken from a segmented control without any
/// visible content of its own.
///
/// It lies on top of the SwiftUI labels, so the lens bends and magnifies them
/// the way it does in the system tab bar.
@available(iOS 26.0, *)
struct NativeTabSelection: UIViewRepresentable {
    let tabs: [TabLargeContent]
    let selectedIndex: Int?
    let isVertical: Bool
    let isRightToLeft: Bool
    let isEnabled: Bool
    @Binding var press: TabBarPress?
    let onSelect: (Int) -> Void
    let onReselect: (Int) -> Void

    func makeUIView(context: Context) -> NativeTabSelectionHost { NativeTabSelectionHost() }

    func updateUIView(_ host: NativeTabSelectionHost, context: Context) {
        let control = host.control
        control.tracker.onPress = { press = $0 }
        control.tracker.onSelect = onSelect
        control.tracker.onReselect = onReselect
        host.largeContentViewer.tabs = isEnabled ? tabs : []
        host.largeContentViewer.onSelect = onSelect

        host.isVertical = isVertical
        // The host still takes the touches of a disabled bar.
        control.isUserInteractionEnabled = isEnabled
        control.setSegmentCount(tabs.count)
        let direction: UISemanticContentAttribute =
            !isVertical && isRightToLeft ? .forceRightToLeft : .forceLeftToRight
        if control.semanticContentAttribute != direction {
            control.semanticContentAttribute = direction
        }
        // While a finger is down the lens belongs to the control.
        if control.tracker.press == nil {
            let index = selectedIndex ?? UISegmentedControl.noSegment
            if control.selectedSegmentIndex != index {
                control.selectedSegmentIndex = index
            }
        }
    }
}

@available(iOS 26.0, *)
final class TabLensControl: UISegmentedControl {
    let tracker = TabPressTracker()
    private var indexBeforePress = UISegmentedControl.noSegment
    /// Where the finger touched the host.
    private var start = CGPoint.zero

    func setSegmentCount(_ count: Int) {
        while numberOfSegments > count {
            removeSegment(at: numberOfSegments - 1, animated: false)
        }
        while numberOfSegments < count {
            insertSegment(with: UIImage(), at: numberOfSegments, animated: false)
        }
    }

    override func addGestureRecognizer(_ recognizer: UIGestureRecognizer) {
        // With very large text the control enlarges the held segment, which is empty
        // here, and cancels the touch. `TabLargeContentViewer` does this job instead.
        if type(of: recognizer) != UILongPressGestureRecognizer.self {
            super.addGestureRecognizer(recognizer)
        }
    }

    override func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
        guard let host = superview as? NativeTabSelectionHost,
              let view = recognizer.view, !view.isDescendant(of: host) else {
            return super.gestureRecognizerShouldBegin(recognizer)
        }
        return recognizer.mayTakeOver(
            from: host, touchedAt: tracker.press == nil ? nil : start, isVertical: host.isVertical
        )
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // The control paints a gray track, which would dim the labels below it.
        // Clearing its background image instead would also remove the lens.
        for case let track as UIImageView in subviews { track.alpha = 0 }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let index = index(at: touch.location(in: self)) else {
            return super.touchesBegan(touches, with: event)
        }
        start = touch.location(in: superview)
        indexBeforePress = selectedSegmentIndex
        // The control only lifts its lens off the selected segment. Selecting the
        // touched one first brings the lens to the finger at once, like in the
        // system tab bar.
        if selectedSegmentIndex != index { selectedSegmentIndex = index }
        super.touchesBegan(touches, with: event)
        tracker.begin(on: index, selectedIndex: indexBeforePress)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        guard let touch = touches.first, let index = index(at: touch.location(in: self)) else { return }
        tracker.move(to: index)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        guard tracker.press != nil, let touch = touches.first,
              let index = index(at: touch.location(in: self)) else { return tracker.cancel() }
        // The control selects the last tab it saw the finger on. The finger may lift from
        // another one, because the system doesn't always report every step in between.
        if selectedSegmentIndex != index { selectedSegmentIndex = index }
        tracker.end(on: index)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        guard tracker.press != nil else { return }
        selectedSegmentIndex = indexBeforePress
        tracker.cancel()
    }

    /// Where the middle of the selected segment lies, from -0.5 at the left end of the
    /// control to 0.5 at the right one.
    var selectedCellPosition: CGFloat? {
        guard selectedSegmentIndex != UISegmentedControl.noSegment else { return nil }
        let position = (CGFloat(selectedSegmentIndex) + 0.5) / CGFloat(numberOfSegments) - 0.5
        return effectiveUserInterfaceLayoutDirection == .rightToLeft ? -position : position
    }

    func index(at point: CGPoint) -> Int? {
        TabBarDragGeometry.nearestIndex(
            to: point,
            frames: TabBarDragGeometry.cellFrames(
                count: numberOfSegments, in: bounds, vertical: false,
                rightToLeft: effectiveUserInterfaceLayoutDirection == .rightToLeft
            ),
            vertical: false
        )
    }
}

@available(iOS 26.0, *)
final class NativeTabSelectionHost: UIView {
    let control = TabLensControl()
    let largeContentViewer = TabLargeContentViewer()
    var isVertical = false
    private var laidOutBounds: CGRect?
    private var laidOutVertical: Bool?

    override init(frame: CGRect) {
        super.init(frame: frame)
        control.backgroundColor = .clear
        // `TabBarSurface` draws the resting selection below the labels.
        control.selectedSegmentTintColor = .clear
        control.apportionsSegmentWidthsByContent = false
        // `TabBarAccessibility` describes the tabs. The segments would report
        // wrong frames while the control is rotated.
        accessibilityElementsHidden = true
        // UI tests would still find them, as buttons without a name.
        accessibilityElements = []
        addSubview(control)

        largeContentViewer.index = { [weak self, control] point in
            self.flatMap { control.index(at: control.convert(point, from: $0)) }
        }
        largeContentViewer.attach(to: self)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        // Nothing of the control is visible until a finger touches it. Resizing it
        // along with the bar would be the largest part of the work in every frame.
        if control.tracker.press != nil { layOutControl() } else { keepLensOnItsTab() }
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        layOutControl()
        return super.hitTest(point, with: event)
    }

    /// The lens needs a moment to dissolve after a touch, while the bar may already
    /// change its size. The control moves along with the tab under the lens meanwhile.
    private func keepLensOnItsTab() {
        guard let old = laidOutBounds, isVertical == laidOutVertical,
              let tab = control.selectedCellPosition else { return }
        let growth = CGSize(width: bounds.width - old.width, height: bounds.height - old.height)
        UIView.performWithoutAnimation {
            control.center = CGPoint(
                x: bounds.midX + (isVertical ? 0 : tab * growth.width),
                y: bounds.midY + (isVertical ? tab * growth.height : 0)
            )
        }
    }

    private func layOutControl() {
        guard bounds != laidOutBounds || isVertical != laidOutVertical else { return }
        laidOutBounds = bounds
        laidOutVertical = isVertical

        // SwiftUI owns the resize animation. Apply each size it supplies at once
        // so UIKit doesn't add a second, lagging animation. Touch and selection
        // animations stay under the segmented control's control.
        UIView.performWithoutAnimation {
            control.bounds = CGRect(origin: .zero, size: isVertical
                ? CGSize(width: bounds.height, height: bounds.width)
                : bounds.size)
            control.center = CGPoint(x: bounds.midX, y: bounds.midY)
            let rotation = isVertical ? CGAffineTransform(rotationAngle: .pi / 2) : .identity
            if control.transform != rotation { control.transform = rotation }
            control.layoutIfNeeded()
        }
    }
}
