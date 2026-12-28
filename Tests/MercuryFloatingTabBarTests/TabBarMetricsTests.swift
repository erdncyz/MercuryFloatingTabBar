import XCTest
@testable import MercuryFloatingTabBar

final class TabBarMetricsTests: XCTestCase {

    private func metrics(
        vertical: Bool = false, strip: CGFloat? = nil, expanded: Bool,
        tabs: Int = 4, regular: Bool = false, icon: CGFloat = 26
    ) -> TabBarMetrics {
        TabBarMetrics(
            isVertical: vertical, stripLength: strip, isExpanded: expanded, showsTitles: true,
            iconSize: icon, tabCount: tabs, isRegularWidth: regular
        )
    }

    func testExpandedBarKeepsItsWidthForUpToFiveTabsAndThenGrows() {
        XCTAssertEqual(metrics(expanded: true, tabs: 2).length(tabCount: 2), 346, accuracy: 0.01)
        XCTAssertEqual(metrics(expanded: true, tabs: 5).length(tabCount: 5), 346, accuracy: 0.01)
        XCTAssertEqual(metrics(expanded: true, tabs: 7).length(tabCount: 7), 476, accuracy: 0.01)
    }

    func testHorizontalThicknessFollowsTheTitles() {
        XCTAssertEqual(metrics(expanded: true).thickness(iconSize: 26), 58)
        XCTAssertEqual(metrics(expanded: false).thickness(iconSize: 26), 46)
        XCTAssertEqual(metrics(expanded: false, regular: true).thickness(iconSize: 26), 50)
    }

    func testVerticalCellsAreSquareAndGrowWithTheIcon() {
        XCTAssertEqual(metrics(vertical: true, expanded: false).cellLength, 48)
        XCTAssertEqual(metrics(vertical: true, expanded: false).thickness, 48)
        XCTAssertEqual(metrics(vertical: true, expanded: true).thickness, 68)
        XCTAssertEqual(metrics(vertical: true, expanded: false, icon: 40).cellLength, 56)
    }

    func testTitlesOnlyShowWhileExpandedAndKeepTheirLayoutWidth() {
        for (vertical, strip) in [(false, nil), (true, nil), (true, 480)] as [(Bool, CGFloat?)] {
            let compact = metrics(vertical: vertical, strip: strip, expanded: false)
            let expanded = metrics(vertical: vertical, strip: strip, expanded: true)
            XCTAssertFalse(compact.showsTitles)
            XCTAssertTrue(expanded.showsTitles)
            XCTAssertEqual(compact.titleWidth, expanded.titleWidth)
        }
    }

    func testStripBarStaysNarrowUntilItIsHeld() {
        XCTAssertEqual(metrics(vertical: true, strip: 480, expanded: false).thickness, 48)
        XCTAssertEqual(metrics(vertical: true, strip: 480, expanded: true).thickness, 84)
    }

    func testAShortStripKeepsRoomForNavigationButtons() {
        // The strip of a closed iPhone Duo: 480 pt in portrait, 360 pt in landscape.
        func cell(_ strip: CGFloat, tabs: Int, icon: CGFloat = 26) -> CGFloat {
            metrics(vertical: true, strip: strip, expanded: false, tabs: tabs, icon: icon).cellLength
        }
        XCTAssertEqual(cell(480, tabs: 5), 52)
        XCTAssertEqual(cell(360, tabs: 3), 52)
        XCTAssertEqual(cell(360, tabs: 4), 47)
        XCTAssertEqual(cell(360, tabs: 5), 44, "Never too small for a finger")
        XCTAssertEqual(cell(360, tabs: 5, icon: 40), 52, "Never too small for the icon")
    }
}
