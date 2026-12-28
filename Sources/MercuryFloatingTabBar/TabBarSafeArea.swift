import SwiftUI
import UIKit

/// Hands the room for the bar on to the view controllers in the content.
///
/// SwiftUI keeps what `safeAreaInset` adds to itself. `NavigationStack`,
/// `NavigationSplitView` and UIKit screens are view controllers, which only inherit
/// the safe area of the window, so their last rows would stay behind the bar.
struct TabBarSafeAreaForwarder: UIViewRepresentable {
    let link: TabBarSafeAreaLink
    /// Measured from the edges of the area the bar was placed in, which this view has
    /// to cover.
    let insets: EdgeInsets

    func makeUIView(context: Context) -> ForwarderView {
        let view = ForwarderView()
        link.view = view
        return view
    }

    func updateUIView(_ view: ForwarderView, context: Context) {
        let isRightToLeft = context.environment.layoutDirection == .rightToLeft
        view.insets = UIEdgeInsets(
            top: 0,
            left: isRightToLeft ? insets.trailing : insets.leading,
            bottom: insets.bottom,
            right: isRightToLeft ? insets.leading : insets.trailing
        )
        view.setNeedsLayout()
    }

    static func dismantleUIView(_ view: ForwarderView, coordinator: ()) {
        view.withdraw()
    }

    final class ForwarderView: UIView {
        var insets = UIEdgeInsets.zero
        private var receivers: [Receiver] = []
        private var isSecondLook = false

        /// A view controller, and what it got from the bar.
        private struct Receiver {
            weak var controller: UIViewController?
            var insets: UIEdgeInsets
        }

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
        }

        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            setNeedsLayout()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            guard window != nil, let parent = enclosingController, let root = parent.viewIfLoaded else { return }
            let area = convert(bounds, to: root)
            for controller in parent.children {
                give(room(for: controller, in: area, of: root), to: controller)
            }
            receivers.removeAll { $0.controller == nil }
            // The pages of a `TabView` are only made while the content lays itself out,
            // which is after the first look but before the second one.
            isSecondLook.toggle()
            if isSecondLook { setNeedsLayout() }
        }

        func withdraw() {
            for receiver in receivers {
                if let controller = receiver.controller { give(.zero, to: controller) }
            }
        }

        private func room(for controller: UIViewController, in area: CGRect, of root: UIView) -> UIEdgeInsets {
            guard let view = controller.viewIfLoaded, let container = view.superview, view.isDescendant(of: root)
            else { return .zero }
            // The container has the same frame, but nothing of what was given before.
            return insets.room(
                for: view.convert(view.bounds, to: root), in: area, inherited: container.safeAreaInsets
            )
        }

        private func give(_ insets: UIEdgeInsets, to controller: UIViewController) {
            let index = receivers.firstIndex { $0.controller === controller }
            let old = index.map { receivers[$0].insets } ?? .zero
            guard insets != old else { return }
            if let index {
                receivers[index].insets = insets
            } else {
                receivers.append(Receiver(controller: controller, insets: insets))
            }
            // The app may have added insets of its own.
            var total = controller.additionalSafeAreaInsets
            total.left += insets.left - old.left
            total.bottom += insets.bottom - old.bottom
            total.right += insets.right - old.right
            controller.additionalSafeAreaInsets = total
        }

        private var enclosingController: UIViewController? {
            var responder: UIResponder? = self
            while let next = responder?.next {
                if let controller = next as? UIViewController { return controller }
                responder = next
            }
            return nil
        }
    }
}

extension UIEdgeInsets {
    /// How much a view needs on top of its `inherited` safe area to respect these
    /// insets of `area`.
    func room(for frame: CGRect, in area: CGRect, inherited: UIEdgeInsets) -> UIEdgeInsets {
        // Pages next to the visible one count as if they were in front.
        let frame = abs(frame.width - area.width) < 1 ? CGRect(origin: CGPoint(x: area.minX, y: frame.minY), size: frame.size) : frame
        guard area.insetBy(dx: -1, dy: -1).contains(frame) else { return .zero }
        return UIEdgeInsets(
            top: 0,
            left: max(left - (frame.minX - area.minX) - inherited.left, 0),
            bottom: max(bottom - (area.maxY - frame.maxY) - inherited.bottom, 0),
            right: max(right - (area.maxX - frame.maxX) - inherited.right, 0)
        )
    }
}

/// Lets the content tell when it may have new view controllers.
@MainActor
final class TabBarSafeAreaLink {
    fileprivate weak var view: UIView?

    fileprivate func contentChanged() { view?.setNeedsLayout() }
}

/// Passes everything through, and reports each new layout of the content.
struct TabBarContentLayout: Layout {
    let link: TabBarSafeAreaLink

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for subview in subviews {
            subview.place(
                at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: ProposedViewSize(bounds.size)
            )
        }
        // Animations can run elsewhere, but they never add view controllers.
        if Thread.isMainThread {
            MainActor.assumeIsolated { link.contentChanged() }
        }
    }
}
