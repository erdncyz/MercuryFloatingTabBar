import SwiftUI
import UIKit

/// Keeps system press, scrub, cancellation and release behavior instead of
/// approximating the Liquid Glass selection lens with a translated SwiftUI view.
@available(iOS 26.0, *)
struct NativeTabSelection<ID: Hashable>: UIViewRepresentable {
    let tabs: [FloatingTabItem<ID>]
    @Binding var selection: ID
    let vertical: Bool
    let indicatorColor: Color
    let rightToLeft: Bool

    func makeUIView(context: Context) -> NativeTabSelectionHost {
        let host = NativeTabSelectionHost()
        host.control.addTarget(context.coordinator, action: #selector(Coordinator.selectTab(_:)), for: .valueChanged)
        return host
    }

    func updateUIView(_ host: NativeTabSelectionHost, context: Context) {
        context.coordinator.parent = self
        let ids = tabs.map(\.id)
        if context.coordinator.ids != ids {
            host.control.removeAllSegments()
            context.coordinator.ids = ids
        }
        for (index, tab) in tabs.enumerated() {
            let title = tab.title.isEmpty ? "Tab \(index + 1)" : tab.title
            let existing = host.control.actionForSegment(at: index)
            if existing?.title != title {
                let action = UIAction(
                    title: title, image: host.placeholderImage,
                    identifier: UIAction.Identifier("mercury-tab-\(index)")
                ) { _ in } // ValueChanged is handled by the coordinator.
                if index < host.control.numberOfSegments {
                    host.control.setAction(action, forSegmentAt: index)
                } else {
                    host.control.insertSegment(action: action, at: index, animated: false)
                }
            }
        }
        host.vertical = vertical
        let direction: UISemanticContentAttribute = !vertical && rightToLeft ? .forceRightToLeft : .forceLeftToRight
        if host.control.semanticContentAttribute != direction {
            host.control.semanticContentAttribute = direction
        }
        let tint = UIColor(indicatorColor)
        if host.control.selectedSegmentTintColor != tint {
            host.control.selectedSegmentTintColor = tint
        }
        if let index = ids.firstIndex(of: selection), host.control.selectedSegmentIndex != index {
            host.control.selectedSegmentIndex = index
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject {
        var parent: NativeTabSelection
        var ids: [ID] = []
        init(_ parent: NativeTabSelection) { self.parent = parent }

        @objc func selectTab(_ sender: UISegmentedControl) {
            guard ids.indices.contains(sender.selectedSegmentIndex) else { return }
            parent.selection = ids[sender.selectedSegmentIndex]
        }
    }
}

@available(iOS 26.0, *)
final class NativeTabSelectionHost: UIView {
    let control = UISegmentedControl()
    let placeholderImage = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1))
        .image { _ in }
        .withRenderingMode(.alwaysOriginal)
    var vertical = false {
        didSet {
            if oldValue != vertical { setNeedsLayout() }
        }
    }
    private var lastLayoutBounds: CGRect?
    private var lastLayoutVertical: Bool?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        control.backgroundColor = .clear
        control.apportionsSegmentWidthsByContent = false
        addSubview(control)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds != lastLayoutBounds || vertical != lastLayoutVertical else { return }
        lastLayoutBounds = bounds
        lastLayoutVertical = vertical

        // SwiftUI owns the outer resize animation. Apply each supplied geometry
        // atomically so UIKit doesn't add a second, lagging lens animation.
        // This only runs when geometry changes; native touch/selection animations
        // remain under the segmented control's control.
        UIView.performWithoutAnimation {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            control.bounds = CGRect(origin: .zero, size: vertical
                ? CGSize(width: bounds.height, height: bounds.width)
                : bounds.size)
            control.center = CGPoint(x: bounds.midX, y: bounds.midY)
            let rotation = vertical ? CGAffineTransform(rotationAngle: .pi / 2) : .identity
            if control.transform != rotation { control.transform = rotation }
            control.layoutIfNeeded()
            CATransaction.commit()
        }
    }
}
