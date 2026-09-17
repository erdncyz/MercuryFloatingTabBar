import XCTest
@testable import MercuryFloatingTabBar

final class TabBarDragGeometryTests: XCTestCase {
    func testHorizontalDragClampsAndIgnoresVerticalMovement() {
        let frames = [CGRect(x: 0, y: 0, width: 60, height: 44),
                      CGRect(x: 70, y: 0, width: 100, height: 44)]
        XCTAssertEqual(TabBarDragGeometry.offset(
            translation: CGSize(width: 500, height: 200), origin: frames[0],
            frames: frames, vertical: false), CGSize(width: 90, height: 0))
        XCTAssertEqual(TabBarDragGeometry.offset(
            translation: CGSize(width: -500, height: 0), origin: frames[0],
            frames: frames, vertical: false), .zero)
    }

    func testVerticalDragSelectsNearestCell() {
        let frames = (0..<4).map { CGRect(x: 0, y: $0 * 44, width: 44, height: 44) }
        let offset = TabBarDragGeometry.offset(
            translation: CGSize(width: 300, height: 95), origin: frames[0],
            frames: frames, vertical: true)
        XCTAssertEqual(offset, CGSize(width: 0, height: 95))
        XCTAssertEqual(TabBarDragGeometry.nearestIndex(
            to: CGPoint(x: 22, y: 22 + offset.height), frames: frames, vertical: true), 2)
    }

    func testRightToLeftUsesMeasuredPositionInsteadOfArrayOrder() {
        let frames = [CGRect(x: 120, y: 0, width: 44, height: 44),
                      CGRect(x: 60, y: 0, width: 44, height: 44),
                      CGRect(x: 0, y: 0, width: 44, height: 44)]
        XCTAssertEqual(TabBarDragGeometry.nearestIndex(
            to: CGPoint(x: 20, y: 22), frames: frames, vertical: false), 2)
        XCTAssertEqual(TabBarDragGeometry.offset(
            translation: CGSize(width: -500, height: 0), origin: frames[0],
            frames: frames, vertical: false), CGSize(width: -120, height: 0))
    }

    func testEmptyAndSingleTabAreSafe() {
        XCTAssertNil(TabBarDragGeometry.nearestIndex(to: .zero, frames: [], vertical: true))
        let frame = CGRect(x: 0, y: 0, width: 44, height: 44)
        XCTAssertEqual(TabBarDragGeometry.offset(
            translation: CGSize(width: 200, height: 200), origin: frame,
            frames: [frame], vertical: true), .zero)
    }
}
