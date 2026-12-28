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

    func testCellsFollowTheReadingDirectionOnlyInHorizontalBars() {
        let bar = CGRect(x: 10, y: 20, width: 400, height: 58), column = CGRect(x: 0, y: 0, width: 68, height: 272)
        func cells(_ bounds: CGRect, vertical: Bool, rtl: Bool) -> [CGRect] {
            TabBarDragGeometry.cellFrames(count: 4, in: bounds, vertical: vertical, rightToLeft: rtl)
        }
        XCTAssertEqual(cells(bar, vertical: false, rtl: false).map(\.minX), [10, 110, 210, 310])
        XCTAssertEqual(cells(bar, vertical: false, rtl: true).map(\.minX), [310, 210, 110, 10])
        XCTAssertEqual(cells(bar, vertical: false, rtl: false)[0].size, CGSize(width: 100, height: 58))
        XCTAssertEqual(cells(column, vertical: true, rtl: true).map(\.minY), [0, 68, 136, 204])
        XCTAssertEqual(TabBarDragGeometry.cellFrames(count: 0, in: bar, vertical: false, rightToLeft: false), [])
    }

    func testEmptyAndSingleTabAreSafe() {
        XCTAssertNil(TabBarDragGeometry.nearestIndex(to: .zero, frames: [], vertical: true))
        let frame = CGRect(x: 0, y: 0, width: 44, height: 44)
        XCTAssertEqual(TabBarDragGeometry.offset(
            translation: CGSize(width: 200, height: 200), origin: frame,
            frames: [frame], vertical: true), .zero)
    }
}
