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

    // MARK: Positions from `minimizesTabBar`

    private let list = UUID()

    /// Scrolls through the offsets the way a scroll view reports them.
    private func scroll(
        _ state: TabBarScrollState, _ offsets: CGFloat..., in source: UUID? = nil, maxOffset: CGFloat = 1000
    ) {
        for offset in offsets {
            state.update(TabBarScrollPosition(offset: offset, maxOffset: maxOffset), from: source ?? list)
        }
    }

    func testBarCollapsesInTheMiddleAndExpandsAtTheEndOfTheContent() {
        let state = TabBarScrollState()
        scroll(state, 0, 100)
        XCTAssertTrue(state.isCompact)
        XCTAssertFalse(state.isAtScrollBottom)

        scroll(state, 600, 1000)
        XCTAssertFalse(state.isCompact)
        XCTAssertTrue(state.isAtScrollBottom)

        scroll(state, 990)
        XCTAssertFalse(state.isAtScrollBottom)
        XCTAssertFalse(state.isCompact)
    }

    func testRubberBandingIsNotScrolling() {
        let state = TabBarScrollState()
        scroll(state, 0, -80, -20, 0)
        XCTAssertFalse(state.isCompact)

        scroll(state, 1000, 1080, 1010, 1000)
        XCTAssertFalse(state.isCompact, "Bouncing back at the end must not collapse the bar")
        XCTAssertTrue(state.isAtScrollBottom)
    }

    func testContentThatFitsNeverCollapsesTheBar() {
        let state = TabBarScrollState()
        scroll(state, 0, 40, 90, 0, maxOffset: 0)
        XCTAssertFalse(state.isCompact)
        XCTAssertFalse(state.isAtScrollBottom)
    }

    func testBarDoesNotCollapseRightBeforeTheEnd() {
        let state = TabBarScrollState()
        scroll(state, 0, 30, maxOffset: 60)
        XCTAssertFalse(state.isCompact, "It would only have to expand again at once")
    }

    func testMovingOnToAnotherScrollViewStartsOver() {
        let state = TabBarScrollState()
        let other = UUID()
        scroll(state, 0, 10)
        scroll(state, 500, in: other)
        XCTAssertFalse(state.isCompact, "The difference between two lists is not scrolling")
        scroll(state, 515, in: other)
        XCTAssertFalse(state.isCompact)
        scroll(state, 530, in: other)
        XCTAssertTrue(state.isCompact)

        scroll(state, 10)
        XCTAssertTrue(state.isCompact, "The way back is not scrolling up either")
    }

    func testAJumpToTheTopStartsOver() {
        let state = TabBarScrollState()
        scroll(state, 0, 20, 0, 10)
        XCTAssertFalse(state.isCompact, "The way down before the jump no longer counts")
    }

    func testAnExpandedBarStaysUntilPeopleScrollDownAgain() {
        let state = TabBarScrollState()
        scroll(state, 0, 100)
        XCTAssertTrue(state.isCompact)

        state.expand()
        XCTAssertFalse(state.isCompact)
        scroll(state, 110)
        XCTAssertFalse(state.isCompact)
        scroll(state, 130)
        XCTAssertTrue(state.isCompact)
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

    func testEveryTabHasANameForVoiceOver() {
        let titled = FloatingTabItem(id: 0, title: "Home", systemImage: "house")
        XCTAssertEqual(titled.accessibilityName(index: 0), "Home")
        XCTAssertNil(titled.badge)
        let labeled = FloatingTabItem(id: 1, title: "Home", systemImage: "house", badge: "3", accessibilityLabel: "Start")
        XCTAssertEqual(labeled.accessibilityName(index: 1), "Start")
        XCTAssertEqual(labeled.badge, "3")
        XCTAssertEqual(FloatingTabItem(id: 2, systemImage: "house").accessibilityName(index: 2), "Tab 3")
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

    func testDefaultColorsKeepTheirContrastInBothAppearances() throws {
        guard #available(iOS 17.0, *) else { throw XCTSkip("Needs the trait mutations of iOS 17") }
        func white(_ color: Color, _ appearance: UIUserInterfaceStyle, _ contrast: UIAccessibilityContrast = .normal) -> CGFloat {
            let traits = UITraitCollection {
                $0.userInterfaceStyle = appearance
                $0.accessibilityContrast = contrast
            }
            var white: CGFloat = 0
            UIColor(color).resolvedColor(with: traits).getWhite(&white, alpha: nil)
            return white
        }
        let style = FloatingTabBarStyle.default
        for color in [style.selectedColor, style.unselectedColor] {
            XCTAssertLessThan(white(color, .light), 0.45)
            XCTAssertGreaterThan(white(color, .dark), 0.45)
            XCTAssertLessThan(white(color, .light, .high), white(color, .light))
            XCTAssertGreaterThan(white(color, .dark, .high), white(color, .dark))
        }
        XCTAssertLessThan(white(style.selectedColor, .light), white(style.unselectedColor, .light))
        XCTAssertGreaterThan(white(style.selectedColor, .dark), white(style.unselectedColor, .dark))
    }
}
