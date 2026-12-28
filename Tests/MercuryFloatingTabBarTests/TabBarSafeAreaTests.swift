import SwiftUI
import XCTest
@testable import MercuryFloatingTabBar

@MainActor
final class TabBarSafeAreaTests: XCTestCase {
    private let phone = CGRect(x: 0, y: 0, width: 402, height: 874)
    private let bottomBar = UIEdgeInsets(top: 0, left: 0, bottom: 100, right: 0)
    private let homeIndicator = UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0)

    func testAScreenGetsOnlyWhatItsSafeAreaIsMissing() {
        XCTAssertEqual(bottomBar.room(for: phone, in: phone, inherited: homeIndicator).bottom, 66)
        XCTAssertEqual(bottomBar.room(for: phone, in: phone, inherited: .zero).bottom, 100)
        let keyboard = UIEdgeInsets(top: 0, left: 0, bottom: 336, right: 0)
        XCTAssertEqual(bottomBar.room(for: phone, in: phone, inherited: keyboard), .zero)
    }

    func testAScreenThatEndsAboveTheBarGetsNothing() {
        let above = CGRect(x: 0, y: 62, width: 402, height: 712)
        XCTAssertEqual(bottomBar.room(for: above, in: phone, inherited: .zero), .zero)
        let halfway = CGRect(x: 0, y: 0, width: 402, height: 814)
        XCTAssertEqual(bottomBar.room(for: halfway, in: phone, inherited: .zero).bottom, 40)
    }

    func testOnlyScreensInsideTheAreaOfTheBarMakeRoom() {
        let area = CGRect(x: 0, y: 0, width: 512, height: 1032)
        let neighbor = CGRect(x: 512, y: 0, width: 864, height: 1032)
        XCTAssertEqual(bottomBar.room(for: neighbor, in: area, inherited: .zero), .zero)
        XCTAssertEqual(bottomBar.room(for: area, in: area, inherited: .zero).bottom, 100)
    }

    func testPagesBesideTheVisibleOneAreReadyBeforeTheyAppear() {
        let next = phone.offsetBy(dx: 402, dy: 0)
        XCTAssertEqual(bottomBar.room(for: next, in: phone, inherited: homeIndicator).bottom, 66)
        let sideBar = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 138)
        XCTAssertEqual(sideBar.room(for: next, in: phone, inherited: .zero).right, 138)
    }

    func testASideBarOnlyConcernsTheColumnNextToIt() {
        let window = CGRect(x: 0, y: 0, width: 1376, height: 1032)
        let sideBar = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 96)
        let sidebar = CGRect(x: 0, y: 0, width: 320, height: 1032)
        let detail = CGRect(x: 320, y: 0, width: 1056, height: 1032)
        XCTAssertEqual(sideBar.room(for: sidebar, in: window, inherited: .zero), .zero)
        XCTAssertEqual(sideBar.room(for: detail, in: window, inherited: .zero).right, 96)
    }

    /// The view controllers of a real window, laid out by UIKit.
    func testViewControllersGetTheRoomAndGiveItBack() async throws {
        let parent = UIViewController(), early = UIViewController(), late = UIViewController()
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
        window.rootViewController = parent
        window.isHidden = false
        func add(_ controller: UIViewController) {
            // SwiftUI also puts a container of the same size around each controller.
            let container = UIView(frame: parent.view.bounds)
            parent.addChild(controller)
            controller.view.frame = container.bounds
            container.addSubview(controller.view)
            parent.view.addSubview(container)
            controller.didMove(toParent: parent)
        }
        early.additionalSafeAreaInsets.bottom = 5
        add(early)
        let forwarder = TabBarSafeAreaForwarder.ForwarderView(frame: parent.view.bounds)
        forwarder.insets.bottom = 100
        parent.view.insertSubview(forwarder, at: 0)
        window.layoutIfNeeded()
        let missing = 100 - parent.view.safeAreaInsets.bottom
        XCTAssertEqual(early.additionalSafeAreaInsets.bottom, 5 + missing, "keeps what the app added")

        add(late)
        forwarder.setNeedsLayout()
        window.layoutIfNeeded()
        XCTAssertEqual(late.additionalSafeAreaInsets.bottom, missing)
        XCTAssertEqual(late.view.safeAreaInsets.bottom, 100)

        // Somebody else changes the value: the bar never fights back.
        late.additionalSafeAreaInsets.bottom = 7
        forwarder.setNeedsLayout()
        window.layoutIfNeeded()
        XCTAssertEqual(late.additionalSafeAreaInsets.bottom, 7)

        late.additionalSafeAreaInsets.bottom = missing
        forwarder.withdraw()
        XCTAssertEqual(early.additionalSafeAreaInsets.bottom, 5)
        XCTAssertEqual(late.additionalSafeAreaInsets.bottom, 0)
    }
}
