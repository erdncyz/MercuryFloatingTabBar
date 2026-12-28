import SwiftUI
import XCTest
@testable import MercuryFloatingTabBar

/// Window sizes, insets and camera areas are recorded from the iOS 27.2 simulator.
final class TabBarPositionTests: XCTestCase {

    private enum Device {
        static let duoClosedPortrait = TabBarSurroundings(
            size: CGSize(width: 466, height: 678),
            safeArea: EdgeInsets(top: 0, leading: 0, bottom: 34, trailing: 84),
            stripEdge: .trailing,
            occlusions: [CGRect(x: 400, y: 29, width: 37, height: 37), CGRect(x: 382, y: 0, width: 84, height: 174)]
        )
        static let duoClosedLandscapeCameraTop = TabBarSurroundings(
            size: CGSize(width: 678, height: 466),
            safeArea: EdgeInsets(top: 0, leading: 84, bottom: 34, trailing: 0),
            stripEdge: .leading,
            occlusions: [CGRect(x: 29, y: 29, width: 37, height: 37), CGRect(x: 0, y: 0, width: 84, height: 82)]
        )
        static let duoClosedLandscapeCameraBottom = TabBarSurroundings(
            size: CGSize(width: 678, height: 466),
            safeArea: EdgeInsets(top: 0, leading: 0, bottom: 34, trailing: 84),
            stripEdge: .trailing,
            occlusions: [CGRect(x: 612, y: 400, width: 37, height: 37), CGRect(x: 594, y: 384, width: 84, height: 82)]
        )
        static let duoOpenLandscape = TabBarSurroundings(
            size: CGSize(width: 951, height: 669),
            safeArea: EdgeInsets(top: 0, leading: 0, bottom: 34, trailing: 84),
            stripEdge: .trailing,
            occlusions: [CGRect(x: 867, y: 0, width: 84, height: 124)]
        )
        static let duoOpenPortrait = TabBarSurroundings(
            size: CGSize(width: 669, height: 951),
            safeArea: EdgeInsets(top: 82, leading: 0, bottom: 34, trailing: 0),
            occlusions: [CGRect(x: 525, y: 0, width: 144, height: 82)]
        )
        static let iPhoneLandscapeIslandTrailing = TabBarSurroundings(
            size: CGSize(width: 956, height: 440),
            safeArea: EdgeInsets(top: 0, leading: 62, bottom: 20, trailing: 62),
            occlusions: [CGRect(x: 902, y: 0, width: 54, height: 440)]
        )
        static let iPhonePortrait = TabBarSurroundings(
            size: CGSize(width: 402, height: 874),
            safeArea: EdgeInsets(top: 62, leading: 0, bottom: 34, trailing: 0),
            occlusions: [CGRect(x: 126, y: 0, width: 150, height: 54)]
        )
        static let iPhoneSEPortrait = TabBarSurroundings(
            size: CGSize(width: 375, height: 667),
            safeArea: EdgeInsets(top: 20, leading: 0, bottom: 0, trailing: 0)
        )
        static let iPadLandscape = TabBarSurroundings(
            size: CGSize(width: 1376, height: 1032),
            safeArea: EdgeInsets(top: 24, leading: 0, bottom: 20, trailing: 0),
            occlusions: []
        )
    }

    private func solve(
        _ placement: FloatingTabBarPlacement, _ surroundings: TabBarSurroundings, length: CGFloat? = nil,
        stripThickness: (CGFloat, CGFloat) = (48, 84)
    ) -> TabBarPosition {
        TabBarPosition.solve(
            placement: placement,
            length: length ?? (placement.isVertical ? 272 : 346), thickness: placement.isVertical ? 68 : 58,
            stripThickness: stripThickness, in: surroundings
        )
    }

    /// The bar's rectangle, the way the layout applies a position.
    private func frame(_ position: TabBarPosition, _ size: CGSize) -> CGRect {
        CGRect(
            x: position.point.x - size.width * position.anchor.x,
            y: position.point.y - size.height * position.anchor.y,
            width: size.width, height: size.height
        )
    }

    // MARK: Automatic placement

    func testAutomaticPlacementFollowsTheStripThenTheHeight() {
        XCTAssertEqual(TabBarPosition.automaticPlacement(stripEdge: .leading, isCompactHeight: true), .leading)
        XCTAssertEqual(TabBarPosition.automaticPlacement(stripEdge: .trailing, isCompactHeight: false), .trailing)
        XCTAssertEqual(TabBarPosition.automaticPlacement(stripEdge: nil, isCompactHeight: true), .trailing)
        XCTAssertEqual(TabBarPosition.automaticPlacement(stripEdge: nil, isCompactHeight: false), .bottom)
    }

    // MARK: iPhone Duo strip

    func testStripMatchesTheSystemTabBarInEveryDuoPose() {
        // Center 48 pt from the edge; 24 pt from the end, or right above the camera.
        let expected: [(TabBarSurroundings, FloatingTabBarPlacement, centerX: CGFloat, bottom: CGFloat)] = [
            (Device.duoClosedPortrait, .trailing, 466 - 48, 678 - 24),
            (Device.duoClosedLandscapeCameraTop, .leading, 48, 466 - 24),
            (Device.duoClosedLandscapeCameraBottom, .trailing, 678 - 48, 384),
            (Device.duoOpenLandscape, .trailing, 951 - 48, 669 - 24),
        ]
        for (surroundings, placement, centerX, bottom) in expected {
            let position = solve(placement, surroundings)
            XCTAssertTrue(position.isInStrip)
            XCTAssertEqual(position.contentInsets, EdgeInsets(), "The strip never takes room from the content")

            let bar = frame(position, CGSize(width: 48, height: 208))
            XCTAssertEqual(bar.midX, centerX, accuracy: 0.01)
            XCTAssertEqual(bar.maxY, bottom, accuracy: 0.01)
            XCTAssertFalse(surroundings.occlusions!.contains { $0.intersects(bar) }, "\(bar)")
            XCTAssertGreaterThanOrEqual(position.maxLength, 208)

        }
    }

    func testAHeldBarInTheStripKeepsItsDistanceToTheScreenEdge() {
        // Glass, material, and material with large icons.
        for thickness: (CGFloat, CGFloat) in [(48, 84), (60, 96), (76, 118)] {
            for (surroundings, placement) in [
                (Device.duoClosedPortrait, FloatingTabBarPlacement.trailing),
                (Device.duoClosedLandscapeCameraTop, .leading),
            ] {
                let position = solve(placement, surroundings, stripThickness: thickness)
                let width = surroundings.size.width
                let resting = frame(position, CGSize(width: thickness.0, height: 208))
                let held = frame(position, CGSize(width: thickness.1, height: 232))
                let restingGap = min(resting.minX, width - resting.maxX)
                XCTAssertGreaterThanOrEqual(restingGap, 0)
                XCTAssertGreaterThanOrEqual(min(held.minX, width - held.maxX), min(restingGap, 10) - 0.01)
            }
        }
    }

    func testAHiddenBarLeavesAcrossItsOwnEdge() {
        for (surroundings, placement) in [
            (Device.iPhonePortrait, FloatingTabBarPlacement.bottom), (Device.iPhoneLandscapeIslandTrailing, .leading),
            (Device.iPhoneLandscapeIslandTrailing, .trailing), (Device.duoClosedPortrait, .trailing),
        ] {
            let shown = solve(placement, surroundings), hidden = shown.outside(surroundings.size)
            let size = placement.isVertical ? CGSize(width: 68, height: 272) : CGSize(width: 346, height: 58)
            let from = frame(shown, size), to = frame(hidden, size)
            XCTAssertFalse(CGRect(origin: .zero, size: surroundings.size).insetBy(dx: -20, dy: -20).intersects(to))
            if placement.isVertical {
                XCTAssertEqual(from.minY, to.minY, accuracy: 0.01)
            } else {
                XCTAssertEqual(from.minX, to.minX, accuracy: 0.01)
            }
            XCTAssertEqual(hidden.contentInsets, EdgeInsets())
        }
    }

    func testTheOppositeEdgeOfTheStripFloatsOverTheContent() {
        let position = solve(.leading, Device.duoClosedPortrait)
        XCTAssertFalse(position.isInStrip)
        XCTAssertEqual(position.point, CGPoint(x: 34, y: 339))
        XCTAssertEqual(position.contentInsets.leading, 34 + 68 + 8)
    }

    func testABottomBarNextToTheStripIsCenteredOnTheContent() {
        let position = solve(.bottom, Device.duoClosedPortrait)
        XCTAssertEqual(position.point, CGPoint(x: 191, y: 644))
        let bar = frame(position, CGSize(width: 346, height: 58))
        XCTAssertLessThanOrEqual(bar.maxX, 466 - 84)
    }

    func testDuoOpenPortraitUsesTheBottom() {
        let position = solve(.bottom, Device.duoOpenPortrait)
        XCTAssertEqual(position.point, CGPoint(x: 334.5, y: 917))
    }

    // MARK: Fold

    func testBarsMoveOffTheFoldOnlyWhileTheDeviceIsPartlyFolded() {
        var landscape = Device.duoOpenLandscape
        let flat = frame(solve(.bottom, landscape), CGSize(width: 346, height: 58))
        XCTAssertEqual(flat.midX, 433.5)

        let fold = CGRect(x: 456, y: 0, width: 40, height: 669)
        landscape.folds = [fold]
        let folded = frame(solve(.bottom, landscape), CGSize(width: 346, height: 58))
        XCTAssertFalse(folded.intersects(fold), "\(folded)")

        var portrait = Device.duoOpenPortrait
        XCTAssertEqual(solve(.trailing, portrait).point.y, 475.5)
        let horizontalFold = CGRect(x: 0, y: 456, width: 669, height: 40)
        portrait.folds = [horizontalFold]
        let side = frame(solve(.trailing, portrait), CGSize(width: 68, height: 272))
        XCTAssertFalse(side.intersects(horizontalFold), "\(side)")
        XCTAssertGreaterThanOrEqual(side.minY, horizontalFold.maxY, "The device stands on its lower half")
        // The bottom bar is nowhere near a horizontal fold.
        XCTAssertEqual(solve(.bottom, portrait).point.x, 334.5)
    }

    // MARK: iPhone landscape

    func testSideBarStaysClearOfTheDynamicIslandAndHugsTheFreeEdge() {
        let surroundings = Device.iPhoneLandscapeIslandTrailing
        let blocked = frame(solve(.trailing, surroundings), CGSize(width: 68, height: 272))
        XCTAssertEqual(blocked.maxX, 956 - 62)
        XCTAssertFalse(surroundings.occlusions!.contains { $0.intersects(blocked) })

        let free = frame(solve(.leading, surroundings), CGSize(width: 68, height: 272))
        XCTAssertEqual(free.minX, 20, "No camera on this side, so the wide inset is not needed")
        XCTAssertEqual(free.midY, 220, "Centered on the window, not on the safe area")
    }

    func testSideBarStaysInTheSafeAreaWhenTheSystemCannotReportTheCamera() {
        var surroundings = Device.iPhoneLandscapeIslandTrailing
        surroundings.occlusions = nil
        XCTAssertEqual(solve(.leading, surroundings).point.x, 62)
        XCTAssertEqual(solve(.trailing, surroundings).point.x, 956 - 62)
    }

    // MARK: Other devices

    func testSideBarStartsBelowTheCornerButtonsOfIOS26() {
        var landscape = Device.iPhoneLandscapeIslandTrailing
        landscape.size = CGSize(width: 874, height: 402)
        landscape.occlusions = nil
        landscape.cornerButtonsHeight = 68
        for placement in [FloatingTabBarPlacement.leading, .trailing] {
            // Three tabs don't reach the buttons, so they stay in the middle.
            let short = solve(placement, landscape, length: 204)
            XCTAssertEqual(short.point.y, 201)
            let long = solve(placement, landscape, length: 272)
            XCTAssertEqual(long.point.y - 136, 76)
            XCTAssertEqual(solve(placement, landscape, length: 340).maxLength, 402 - 20 - 76)
        }
    }

    func testBottomBarSitsOnTheSafeAreaOrKeepsAMinimumGap() {
        XCTAssertEqual(solve(.bottom, Device.iPhonePortrait).point, CGPoint(x: 201, y: 840))
        XCTAssertEqual(solve(.bottom, Device.iPhoneSEPortrait).point, CGPoint(x: 187.5, y: 647))
        XCTAssertEqual(solve(.bottom, Device.iPadLandscape).point, CGPoint(x: 688, y: 1012))
    }

    func testBarsThatFillTheWindowKeepAMarginOnBothSides() {
        let position = TabBarPosition.solve(
            placement: .bottom, length: 544, thickness: 58, stripThickness: (48, 84), in: Device.iPhonePortrait
        )
        XCTAssertEqual(position.maxLength, 402 - 2 * 16)
        XCTAssertEqual(position.point.x, 201)
    }

    func testContentLeavesRoomForTheExpandedBar() {
        XCTAssertEqual(solve(.bottom, Device.iPhonePortrait).contentInsets.bottom, 34 + 58 + 8)
        XCTAssertEqual(solve(.trailing, Device.iPadLandscape).contentInsets.trailing, 20 + 68 + 8)
        XCTAssertEqual(solve(.trailing, Device.iPadLandscape).contentInsets.bottom, 0)
    }

    func testTinyWindowsNeverProduceNegativeRoom() {
        for placement in FloatingTabBarPlacement.allCases {
            var surroundings = TabBarSurroundings(size: CGSize(width: 10, height: 10))
            surroundings.stripEdge = .trailing
            let position = solve(placement, surroundings)
            XCTAssertGreaterThanOrEqual(position.maxLength, 0)
            XCTAssertTrue(position.point.x.isFinite && position.point.y.isFinite)
        }
    }
}
