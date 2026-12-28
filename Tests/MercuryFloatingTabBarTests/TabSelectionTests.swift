import UIKit
import XCTest
@testable import MercuryFloatingTabBar

@MainActor
final class TabPressTrackerTests: XCTestCase {
    private let tracker = TabPressTracker()
    private var selections: [Int] = []
    private var reselections: [Int] = []

    override func setUp() async throws {
        tracker.onSelect = { [weak self] in self?.selections.append($0) }
        tracker.onReselect = { [weak self] in self?.reselections.append($0) }
    }

    func testATapSelectsAnotherTab() {
        tracker.begin(on: 2, selectedIndex: 0)
        XCTAssertEqual(tracker.press, TabBarPress(index: 2))
        tracker.end(on: 2)
        XCTAssertEqual(selections, [2])
        XCTAssertEqual(reselections, [])
        XCTAssertNil(tracker.press)
    }

    func testATapOnTheSelectedTabIsReported() {
        tracker.begin(on: 1, selectedIndex: 1)
        tracker.end(on: 1)
        XCTAssertEqual(selections, [])
        XCTAssertEqual(reselections, [1])
    }

    func testADragThatReturnsToTheSelectedTabDoesNothing() {
        tracker.begin(on: 1, selectedIndex: 1)
        tracker.move(to: 2)
        XCTAssertEqual(tracker.press?.index, 2)
        tracker.move(to: 1)
        tracker.end(on: 1)
        XCTAssertEqual(selections, [])
        XCTAssertEqual(reselections, [])
    }

    /// Not every step of a quick finger gets reported.
    func testAFingerThatLiftsFromTheSelectedTabHasNotTappedIt() {
        tracker.begin(on: 2, selectedIndex: 0)
        tracker.end(on: 0)
        XCTAssertEqual(selections, [])
        XCTAssertEqual(reselections, [])
        XCTAssertNil(tracker.press)
    }

    func testACancelledTouchSelectsNothing() {
        tracker.begin(on: 3, selectedIndex: 0)
        tracker.cancel()
        tracker.end(on: 3)
        XCTAssertNil(tracker.press)
        XCTAssertEqual(selections, [])
    }

    func testARestingFingerHoldsTheBarUntilItLifts() async throws {
        var states: [Bool?] = []
        tracker.onPress = { states.append($0?.isHeld) }
        tracker.begin(on: 0, selectedIndex: 0)
        XCTAssertEqual(tracker.press?.isHeld, false)
        try await Task.sleep(for: .milliseconds(600))
        XCTAssertEqual(tracker.press?.isHeld, true)
        tracker.move(to: 1)
        XCTAssertEqual(tracker.press?.isHeld, true)
        tracker.end(on: 1)
        XCTAssertEqual(states, [false, true, true, nil])
    }

    func testAShortTapNeverHoldsTheBar() async throws {
        tracker.begin(on: 0, selectedIndex: 1)
        tracker.end(on: 0)
        try await Task.sleep(for: .milliseconds(400))
        XCTAssertNil(tracker.press)
    }
}

@MainActor
final class TabTouchViewTests: XCTestCase {

    func testTheEdgeOfTheBarBelongsToTheNearestTab() {
        let view = TabTouchView(frame: CGRect(x: 0, y: 0, width: 412, height: 74))
        view.tabCount = 4
        view.rim = CGSize(width: 6, height: 8)
        XCTAssertEqual(view.index(at: CGPoint(x: 1, y: 37)), 0)
        XCTAssertEqual(view.index(at: CGPoint(x: 105, y: 1)), 0)
        XCTAssertEqual(view.index(at: CGPoint(x: 107, y: 73)), 1)
        XCTAssertEqual(view.index(at: CGPoint(x: 411, y: 37)), 3)
        view.isRightToLeft = true
        XCTAssertEqual(view.index(at: CGPoint(x: 1, y: 37)), 3)
        view.isVertical = true
        view.frame.size = CGSize(width: 80, height: 284)
        XCTAssertEqual(view.index(at: CGPoint(x: 40, y: 1)), 0)
        XCTAssertEqual(view.index(at: CGPoint(x: 40, y: 283)), 3)
    }

    func testADisabledBarKeepsItsTouches() {
        let view = TabTouchView(frame: CGRect(x: 0, y: 0, width: 412, height: 74))
        view.isEnabled = false
        XCTAssertIdentical(view.hitTest(CGPoint(x: 1, y: 1), with: nil), view)
    }
}

/// Gestures of the app on views that contain the bar.
@MainActor
final class SurroundingGestureTests: XCTestCase {

    private final class Pan: UIPanGestureRecognizer {
        var way = CGPoint.zero
        override func translation(in view: UIView?) -> CGPoint { way }
    }

    /// Stands for the gestures of SwiftUI, which have no public class.
    private final class Other: UIGestureRecognizer {
        var point = CGPoint.zero
        override func location(in view: UIView?) -> CGPoint { point }
    }

    func testOnlyAPanAcrossTheBarTakesOver() {
        let bar = UIView(), pan = Pan()
        pan.way = CGPoint(x: 12, y: 5)
        XCTAssertFalse(pan.mayTakeOver(from: bar, touchedAt: nil, isVertical: false))
        XCTAssertTrue(pan.mayTakeOver(from: bar, touchedAt: nil, isVertical: true))
        pan.way = CGPoint(x: -5, y: -12)
        XCTAssertTrue(pan.mayTakeOver(from: bar, touchedAt: nil, isVertical: false))
        XCTAssertFalse(pan.mayTakeOver(from: bar, touchedAt: nil, isVertical: true))
    }

    func testOtherGesturesTakeOverOnceTheFingerLeavesAcrossTheBar() {
        let bar = UIView(), gesture = Other()
        let start = CGPoint(x: 100, y: 30)
        for (point, takesOver) in [
            (start, false), // a tap or a long press
            (CGPoint(x: 101, y: 35), false), // a finger never rests exactly
            (CGPoint(x: 112, y: 33), false), // on its way to another tab
            (CGPoint(x: 103, y: 41), true)
        ] {
            gesture.point = point
            XCTAssertEqual(gesture.mayTakeOver(from: bar, touchedAt: start, isVertical: false), takesOver, "\(point)")
            XCTAssertFalse(gesture.mayTakeOver(from: bar, touchedAt: nil, isVertical: false))
        }
        gesture.point = CGPoint(x: 112, y: 33)
        XCTAssertTrue(gesture.mayTakeOver(from: bar, touchedAt: start, isVertical: true))
    }

    func testAPointerAboveTheBarStaysVisibleToTheViewsAroundIt() {
        XCTAssertTrue(UIHoverGestureRecognizer().mayTakeOver(from: UIView(), touchedAt: nil, isVertical: false))
    }
}

/// The parts of the system control the bar relies on. They may change with every iOS version.
@MainActor
final class TabLensControlTests: XCTestCase {

    func testSegmentsFollowTheTabs() throws {
        guard #available(iOS 26.0, *) else { throw XCTSkip("The lens needs iOS 26") }
        let control = TabLensControl(frame: CGRect(x: 0, y: 0, width: 400, height: 58))
        for count in [4, 6, 2] {
            control.setSegmentCount(count)
            XCTAssertEqual(control.numberOfSegments, count)
        }
        control.setSegmentCount(4)
        XCTAssertEqual(control.index(at: CGPoint(x: 150, y: 29)), 1)
        control.semanticContentAttribute = .forceRightToLeft
        XCTAssertEqual(control.index(at: CGPoint(x: 150, y: 29)), 2)
    }

    func testControlShowsNoTrackAndNoEmptyLargeContent() throws {
        guard #available(iOS 26.0, *) else { throw XCTSkip("The lens needs iOS 26") }
        let host = NativeTabSelectionHost(frame: CGRect(x: 0, y: 0, width: 400, height: 58))
        host.control.setSegmentCount(4)
        host.control.selectedSegmentIndex = 1
        XCTAssertNotNil(host.hitTest(CGPoint(x: 150, y: 29), with: nil))
        XCTAssertEqual(host.control.bounds.size, host.bounds.size)
        for case let track as UIImageView in host.control.subviews { XCTAssertEqual(track.alpha, 0) }
        XCTAssertFalse((host.control.gestureRecognizers ?? []).contains { type(of: $0) == UILongPressGestureRecognizer.self })
        XCTAssertTrue(host.accessibilityElementsHidden)
        XCTAssertEqual(host.accessibilityElements?.count, 0)
    }

    /// Not every step of a quick finger gets reported, but always where it lifts.
    func testTheTabUnderTheLiftedFingerIsSelected() throws {
        guard #available(iOS 26.0, *) else { throw XCTSkip("The lens needs iOS 26") }
        for (start, end, selection) in [(50, 250, 2), (350, 150, 1), (150, 150, 1)] {
            let host = NativeTabSelectionHost(frame: CGRect(x: 0, y: 0, width: 400, height: 58))
            let control = host.control, touch = Touch()
            var selections: [Int] = []
            control.tracker.onSelect = { selections.append($0) }
            control.setSegmentCount(4)
            control.selectedSegmentIndex = 0
            touch.point = CGPoint(x: start, y: 29)
            _ = host.hitTest(touch.point, with: nil)
            control.touchesBegan([touch], with: nil)
            touch.point.x = CGFloat(end)
            control.touchesEnded([touch], with: nil)
            XCTAssertEqual(selections, [selection])
            XCTAssertEqual(control.selectedSegmentIndex, selection)
            XCTAssertNil(control.tracker.press)
        }
    }

    private final class Touch: UITouch {
        var point = CGPoint.zero
        override func location(in view: UIView?) -> CGPoint { point }
    }

    func testControlTurnsWithAVerticalBar() throws {
        guard #available(iOS 26.0, *) else { throw XCTSkip("The lens needs iOS 26") }
        let host = NativeTabSelectionHost(frame: CGRect(x: 0, y: 0, width: 68, height: 272))
        host.isVertical = true
        host.control.setSegmentCount(4)
        _ = host.hitTest(CGPoint(x: 34, y: 100), with: nil)
        XCTAssertEqual(host.control.bounds.size, CGSize(width: 272, height: 68))
        XCTAssertEqual(host.control.index(at: host.control.convert(CGPoint(x: 34, y: 100), from: host)), 1)
        XCTAssertEqual(host.control.index(at: host.control.convert(CGPoint(x: 34, y: 260), from: host)), 3)
    }

    /// The bar may change its size right after a touch, while the lens still dissolves.
    func testTheLensStaysOnItsTabWhileTheBarChangesItsSize() throws {
        guard #available(iOS 26.0, *) else { throw XCTSkip("The lens needs iOS 26") }
        let compact = CGSize(width: 240, height: 46), expanded = CGSize(width: 360, height: 58)
        for (isVertical, isRightToLeft) in [(false, false), (false, true), (true, false)] {
            func turned(_ size: CGSize) -> CGRect {
                CGRect(origin: .zero, size: isVertical ? CGSize(width: size.height, height: size.width) : size)
            }
            let host = NativeTabSelectionHost(frame: turned(compact)), control = host.control
            host.isVertical = isVertical
            control.semanticContentAttribute = isRightToLeft ? .forceRightToLeft : .forceLeftToRight
            control.setSegmentCount(4)
            control.selectedSegmentIndex = 3
            _ = host.hitTest(CGPoint(x: 10, y: 10), with: nil)

            for size in [expanded, compact] {
                host.bounds = turned(size)
                host.layoutIfNeeded()
                XCTAssertEqual(control.bounds.size, compact, "Only a touch lays the control out again")
                let lens = control.convert(CGPoint(x: isRightToLeft ? 30 : 210, y: 23), to: host)
                let tab = CGPoint(x: size.width * (isRightToLeft ? 0.125 : 0.875), y: size.height / 2)
                XCTAssertEqual(isVertical ? lens.y : lens.x, tab.x, accuracy: 0.01)
                XCTAssertEqual(isVertical ? lens.x : lens.y, tab.y, accuracy: 0.01)
            }

            host.bounds = turned(expanded)
            _ = host.hitTest(CGPoint(x: 10, y: 10), with: nil)
            XCTAssertEqual(control.bounds.size, expanded)
            XCTAssertEqual(control.center.x, host.bounds.midX, accuracy: 0.01)
            XCTAssertEqual(control.center.y, host.bounds.midY, accuracy: 0.01)
        }
    }
}
