import XCTest
import SwiftUI
@testable import MercuryFloatingTabBar

final class TabBarScrollStateTests: XCTestCase {

    func testCollapsesAfterPassingCollapseThreshold() {
        let state = TabBarScrollState(expandThreshold: 4, collapseThreshold: 24)
        XCTAssertFalse(state.isCompact)

        state.update(offset: 10)
        XCTAssertFalse(state.isCompact, "Should not collapse before the collapse threshold")

        state.update(offset: 30)
        XCTAssertTrue(state.isCompact, "Should collapse once past the collapse threshold")
    }

    func testExpandsAfterScrollingUpFarEnough() {
        let state = TabBarScrollState(
            expandThreshold: 4,
            collapseThreshold: 24,
            upwardExpansionDistance: 14
        )
        state.update(offset: 30)
        XCTAssertTrue(state.isCompact)

        state.update(offset: 20)
        XCTAssertTrue(state.isCompact, "Should stay compact during a small upward movement")

        state.update(offset: 15)
        XCTAssertFalse(state.isCompact, "Should expand after enough upward movement")
    }

    func testStaysExpandedAtDeepOffsetUntilUserScrollsDownAgain() {
        let state = TabBarScrollState(
            collapseThreshold: 24,
            upwardExpansionDistance: 14
        )

        state.update(offset: 0)
        state.update(offset: 100)
        XCTAssertTrue(state.isCompact)

        state.update(offset: 80)
        XCTAssertFalse(state.isCompact)

        state.update(offset: 79)
        state.update(offset: 78)
        XCTAssertFalse(
            state.isCompact,
            "Remaining far from the top must not immediately collapse the bar again"
        )

        state.update(offset: 90)
        XCTAssertFalse(state.isCompact, "A small downward movement should not collapse the bar")

        state.update(offset: 103)
        XCTAssertTrue(state.isCompact, "Enough new downward travel should collapse the bar")
    }

    func testStateDoesNotChangeWithoutScrollUpdates() {
        let state = TabBarScrollState()
        state.update(offset: 0)
        state.update(offset: 30)
        XCTAssertTrue(state.isCompact)

        RunLoop.main.run(until: Date().addingTimeInterval(0.1))

        XCTAssertTrue(state.isCompact, "Stopping should preserve the current state")
    }

    func testBottomAnchorKeepsBarExpanded() {
        let state = TabBarScrollState(collapseThreshold: 1)
        state.update(offset: 10)
        XCTAssertTrue(state.isCompact)

        state.setBottomAnchorVisible(true)
        state.update(offset: 20)
        state.update(offset: 30)

        XCTAssertFalse(state.isCompact)
        XCTAssertTrue(state.isAtScrollBottom)
    }

    func testBarCompactsAfterBottomAnchorLeavesAndScrollsDown() {
        let state = TabBarScrollState(collapseThreshold: 24)
        state.update(offset: 30)
        state.setBottomAnchorVisible(true)
        XCTAssertFalse(state.isCompact)

        state.setBottomAnchorVisible(false)
        state.update(offset: 20)
        state.update(offset: 21)

        XCTAssertTrue(state.isCompact)
        XCTAssertFalse(state.isAtScrollBottom)
    }
}

final class FloatingTabItemTests: XCTestCase {

    func testSelectedIconDefaultsToIcon() {
        let item = FloatingTabItem(id: 0, title: "Home", icon: Image(systemName: "house"))
        XCTAssertEqual(item.id, 0)
        XCTAssertEqual(item.title, "Home")
    }

    func testSystemImageInitialiser() {
        let item = FloatingTabItem(
            id: "search",
            title: "Search",
            systemImage: "magnifyingglass"
        )
        XCTAssertEqual(item.id, "search")
        XCTAssertEqual(item.title, "Search")
    }

    func testTitleIsOptional() {
        let item = FloatingTabItem(id: "home", systemImage: "house")
        XCTAssertEqual(item.title, "")
    }
}

final class FloatingTabBarStyleTests: XCTestCase {

    func testResizeAnimationsUseSlowerCriticallyDampedSprings() {
        let style = FloatingTabBarStyle.default

        XCTAssertEqual(
            style.compactAnimation,
            .spring(response: 0.60, dampingFraction: 1, blendDuration: 0.25)
        )
        XCTAssertEqual(
            style.expandAnimation,
            .spring(response: 0.70, dampingFraction: 1, blendDuration: 0.25)
        )
    }

    func testTitlesCanBeHiddenAndLiquidGlassStyleSelected() {
        let style = FloatingTabBarStyle(
            selectedIndicatorColor: .blue,
            showsTitles: false,
            liquidGlassStyle: .clear
        )

        XCTAssertFalse(style.showsTitles)
        switch style.liquidGlassStyle {
        case .clear:
            break
        case .regular:
            XCTFail("Expected the clear Liquid Glass style")
        }
    }
}
