import XCTest

/// Uses the demo like a person would. Meant for every iPhone and iPad simulator, and
/// for an iPhone Duo in any pose.
final class TabBarUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    override func tearDownWithError() throws {
        XCUIDevice.shared.orientation = .portrait
    }

    // MARK: Selection

    @MainActor
    func testATapSelectsATab() {
        let demo = Demo()
        for index in [2, 3, 1, 0] {
            demo.tab(index).tap()
            XCTAssertTrue(demo.wait { $0.selectedTabs == [index] })
        }
    }

    @MainActor
    func testADragSelectsTheTabUnderTheFinger() {
        let demo = Demo()
        for placement in [Placement.bottom, .left] {
            demo.move(to: placement)
            demo.tab(0).press(
                forDuration: 0.2, thenDragTo: demo.tab(2), withVelocity: 300, thenHoldForDuration: 0.2
            )
            XCTAssertTrue(demo.wait { $0.selectedTabs == [2] }, "\(placement): \(demo.look().selectedTabs)")
            demo.tab(0).tap()
            XCTAssertTrue(demo.wait { $0.selectedTabs == [0] }, "\(placement)")
        }
    }

    @MainActor
    func testASecondTapScrollsBackToTheTop() {
        let demo = Demo()
        demo.scrollDown()
        XCTAssertTrue(demo.wait { $0.picker.map { $0.maxY < 0 } ?? true })
        // SwiftUI ignores `scrollTo` while a list still glides.
        demo.waitUntilTheListRests()
        demo.tab(0).tap()
        XCTAssertTrue(demo.wait { $0.picker.map { $0.minY > 0 } ?? false })
    }

    // MARK: Scrolling

    @MainActor
    func testScrollingDownMakesTheBarCompact() throws {
        guard #available(iOS 18.0, *) else { throw XCTSkip("Needs the scroll positions of iOS 18") }
        let demo = Demo()
        demo.move(to: .bottom)
        let expanded = demo.look().bar.width
        demo.scrollDown()
        XCTAssertTrue(demo.wait { $0.bar.width < expanded * 0.8 })
        demo.scrollUp()
        XCTAssertTrue(demo.wait { abs($0.bar.width - expanded) < 1 })
    }

    @MainActor
    func testAnotherTabExpandsTheCompactBar() throws {
        guard #available(iOS 18.0, *) else { throw XCTSkip("Needs the scroll positions of iOS 18") }
        let demo = Demo()
        demo.move(to: .bottom)
        let expanded = demo.look().bar.width
        demo.scrollDown()
        XCTAssertTrue(demo.wait { $0.bar.width < expanded * 0.8 })
        demo.waitUntilTheListRests()
        demo.tab(1).tap()
        XCTAssertTrue(demo.wait { $0.selectedTabs == [1] && abs($0.bar.width - expanded) < 1 })
    }

    @MainActor
    func testTheLastRowScrollsClearOfTheBar() {
        let demo = Demo()
        demo.move(to: .bottom)
        func isLastRowClear() -> Bool {
            let look = demo.look()
            return look.rows["Satır 30"].map { $0.maxY < look.bar.minY } ?? false
        }
        for _ in 0..<20 where !isLastRowClear() { demo.scrollDown() }
        XCTAssertTrue(isLastRowClear())
    }

    // MARK: Placement

    @MainActor
    func testEveryPlacementStaysOnTheScreenAndBesideTheContent() throws {
        let demo = Demo()
        for orientation in [UIDeviceOrientation.portrait, .landscapeLeft, .landscapeRight] {
            demo.turn(to: orientation)
            for placement in Placement.allCases {
                demo.move(to: placement)
                let look = demo.look(), bar = look.bar
                let place = "\(placement), orientation \(orientation.rawValue): \(bar) in \(look.window)"
                XCTAssertTrue(look.window.contains(bar), place)
                for (index, tab) in look.tabs.enumerated() {
                    XCTAssertGreaterThanOrEqual(min(tab.width, tab.height), 44, place)
                    XCTAssertTrue(demo.tab(index).isHittable, place)
                }
                switch placement {
                case .bottom: XCTAssertGreaterThan(bar.width, bar.height, place)
                case .left: XCTAssertLessThan(bar.maxX, look.window.midX, place)
                case .right: XCTAssertGreaterThan(bar.minX, look.window.midX, place)
                case .automatic: break
                }
                if bar.height > bar.width {
                    let content = try XCTUnwrap(look.picker)
                    XCTAssertFalse(bar.insetBy(dx: 1, dy: -1000).intersects(content), place)
                }
            }
        }
    }

    // MARK: Accessibility

    @MainActor
    func testTabsPassTheAccessibilityAudit() throws {
        let demo = Demo()
        try demo.app.performAccessibilityAudit(for: [.hitRegion, .sufficientElementDescription, .trait])
    }
}

private enum Placement: String, CaseIterable {
    case automatic = "Otomatik", bottom = "Alt", left = "Sol", right = "Sağ"
}

@MainActor
private struct Demo {
    let app = XCUIApplication()

    init() {
        app.launch()
        XCTAssertTrue(app.buttons[Placement.automatic.rawValue].waitForExistence(timeout: 20))
        XCTAssertEqual(look().tabs.count, 4)
        move(to: .automatic)
    }

    func scrollDown() { dragTheList(from: 0.7, to: 0.3) }
    func scrollUp() { dragTheList(from: 0.3, to: 0.7) }

    /// Not `swipeUp`: it doesn't scroll down on an open iPhone Duo that is upside down.
    private func dragTheList(from start: CGFloat, to end: CGFloat) {
        let list = app.scrollViews.firstMatch
        list.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: start)).press(
            forDuration: 0.02,
            thenDragTo: list.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: end)),
            withVelocity: .fast, thenHoldForDuration: 0
        )
    }

    /// The tabs are the only buttons besides the segments of the placement picker.
    func tab(_ index: Int) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "NOT (label IN %@)", Placement.allCases.map(\.rawValue)))
            .element(boundBy: index)
    }

    /// An iPhone Duo stays the way it is, because tests can't turn it.
    func turn(to orientation: UIDeviceOrientation) {
        XCUIDevice.shared.orientation = orientation
        let deadline = Date().addingTimeInterval(3)
        var last = CGRect.null
        while Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.3))
            let look = look()
            if look.bar == last, (look.window.width > look.window.height) == orientation.isLandscape { return }
            last = look.bar
        }
    }

    /// Picks a placement and waits until the bar has arrived.
    func move(to placement: Placement) {
        app.buttons[placement.rawValue].firstMatch.tap()
        var last = CGRect.null
        XCTAssertTrue(wait { look in
            defer { last = look.bar }
            return look.placement == placement && look.bar == last
        }, "\(placement)")
    }

    func waitUntilTheListRests() {
        var last: [String: CGRect] = [:]
        XCTAssertTrue(wait { look in
            defer { last = look.rows }
            return look.rows == last
        })
    }

    func wait(_ condition: (Look) -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(8)
        while !condition(look()) {
            if Date() > deadline { return false }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return true
    }

    func look() -> Look {
        var look = Look()
        if let root = try? app.snapshot() { look.add(root) }
        return look
    }
}

/// What is on the screen at one moment. Much faster than a query for every element.
private struct Look {
    var window = CGRect.zero
    var tabs: [CGRect] = []
    var selectedTabs: [Int] = []
    var rows: [String: CGRect] = [:]
    var picker: CGRect?
    var placement: Placement?

    var bar: CGRect { tabs.reduce(.null) { $0.union($1) } }

    mutating func add(_ element: any XCUIElementSnapshot) {
        switch element.elementType {
        case .window where picker == nil:
            // The frame of the app itself is out of date on an iPhone Duo that was turned.
            window = element.frame
        case .segmentedControl:
            picker = element.frame
        case .button:
            if let placement = Placement(rawValue: element.label) {
                if element.isSelected { self.placement = placement }
            } else {
                if element.isSelected { selectedTabs.append(tabs.count) }
                tabs.append(element.frame)
            }
        case .staticText:
            rows[element.label] = element.frame
        default:
            break
        }
        for child in element.children { add(child) }
    }
}
