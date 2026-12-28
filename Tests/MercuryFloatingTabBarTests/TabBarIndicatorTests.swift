import SwiftUI
import XCTest
@testable import MercuryFloatingTabBar

final class TabBarIndicatorTests: XCTestCase {
    private func step(_ index: Int, vertical: Bool = false, rtl: Bool = false) -> TabBarIndicatorStep {
        TabBarIndicatorStep(index: index, tabCount: 4, isVertical: vertical, isRightToLeft: rtl)
    }

    /// Where the mark ends up, seen from the first cell of a bar with cells of 80 x 60 points.
    private func distance(_ step: TabBarIndicatorStep) -> CGPoint {
        let transform = step.effectValue(size: CGSize(width: 80, height: 60))
        return CGPoint(x: transform.m31, y: transform.m32)
    }

    func testIndicatorMovesAlongTheBar() {
        XCTAssertEqual(distance(step(0)), .zero)
        XCTAssertEqual(distance(step(2)), CGPoint(x: 160, y: 0))
        XCTAssertEqual(distance(step(2, vertical: true)), CGPoint(x: 0, y: 120))
    }

    func testOnlyHorizontalBarsAreMirrored() {
        XCTAssertEqual(distance(step(0, rtl: true)), CGPoint(x: 240, y: 0))
        XCTAssertEqual(distance(step(2, vertical: true, rtl: true)), CGPoint(x: 0, y: 120))
    }

    func testIndicatorIsOnItsWayBetweenTwoTabs() {
        var way = step(3).animatableData - step(1).animatableData
        way.scale(by: 0.5)
        var moving = step(1)
        moving.animatableData += way
        XCTAssertEqual(distance(moving), CGPoint(x: 160, y: 0))
    }
}
