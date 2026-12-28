import SwiftUI

/// Describes the bar to assistive technologies as a tab bar whose tabs are as
/// large as their cells, whatever draws the bar and takes its touches.
struct TabBarAccessibility<ID: Hashable>: ViewModifier {
    let tabs: [FloatingTabItem<ID>]
    let selectedIndex: Int?
    let isVertical: Bool
    let activate: (Int) -> Void

    func body(content: Content) -> some View {
        content
            .accessibilityHidden(true)
            // UI tests see hidden elements too. Sorted first, they lie below the tabs
            // instead of taking their taps.
            .accessibilityElement(children: .contain)
            .accessibilitySortPriority(1)
            .overlay {
                cells
                    .accessibilityElement(children: .contain)
                    .accessibilityAddTraits(tabBarTrait)
                    .allowsHitTesting(false)
            }
    }

    private var cells: some View {
        let stack = isVertical ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        return stack {
            ForEach(Array(tabs.enumerated()), id: \.element.id) { index, tab in
                Color.clear
                    .accessibilityElement()
                    .accessibilityLabel(Text(verbatim: tab.accessibilityName(index: index)))
                    .accessibilityValue(Text(verbatim: tab.badge ?? ""))
                    .accessibilityAddTraits(index == selectedIndex ? [.isButton, .isSelected] : .isButton)
                    .accessibilityAction { activate(index) }
            }
        }
    }

    private var tabBarTrait: AccessibilityTraits {
        if #available(iOS 17.0, *) { return .isTabBar }
        return []
    }
}
