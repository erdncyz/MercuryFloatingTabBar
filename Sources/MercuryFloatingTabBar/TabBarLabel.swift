import SwiftUI

/// A tab's icon, title and badge. Looks the same on every iOS version.
struct TabBarLabel: View {
    let icon: Image
    let selectedIcon: Image
    let title: String
    let badge: String?
    let isSelected: Bool
    /// The tab is under the finger.
    let isPressed: Bool
    let showsTitle: Bool
    let spacing: CGFloat
    let iconSize: CGFloat
    let titleFont: Font
    let selectedColor: Color
    let unselectedColor: Color

    var body: some View {
        TabBarLabelLayout(showsTitle: showsTitle, spacing: spacing) {
            TabBarCrossfade(
                showsSecond: isSelected,
                first: icon.renderingMode(.template).resizable().scaledToFit().foregroundStyle(unselectedColor),
                second: selectedIcon.renderingMode(.template).resizable().scaledToFit().foregroundStyle(selectedColor)
            )
            .frame(width: iconSize, height: iconSize)
            .overlay(alignment: .topTrailing) {
                if let badge {
                    TabBarBadge(text: badge)
                }
            }

            if !title.isEmpty {
                TabBarCrossfade(
                    showsSecond: isSelected,
                    first: Text(title).foregroundStyle(unselectedColor),
                    second: Text(title).foregroundStyle(selectedColor)
                )
                .font(titleFont)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .modifier(TabBarTitleReveal(progress: showsTitle ? 1 : 0))
            }
        }
        .scaleEffect(isPressed ? 1.12 : 1)
    }
}

/// Fades between two looks of the same thing. Animating a color instead would make
/// Liquid Glass resolve it again in every frame, on the main thread.
private struct TabBarCrossfade<First: View, Second: View>: View {
    let showsSecond: Bool
    let first: First
    let second: Second

    var body: some View {
        ZStack {
            first.opacity(showsSecond ? 0 : 1)
            second.opacity(showsSecond ? 1 : 0)
        }
    }
}

/// Shows a title only while the resizing bar is large enough to hold it, however
/// fast the app's animation is.
private struct TabBarTitleReveal: ViewModifier, Animatable {
    /// 0 in the compact bar, 1 in the expanded one.
    var progress: Double

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        // Halfway, the edge of the bar has passed the title.
        content.opacity(min(max(2 * progress - 1, 0), 1))
    }
}

extension View {
    /// Keeps this view's place in step with its container while the animations
    /// inside it follow a different curve.
    @ViewBuilder
    func keepingPlace() -> some View {
        if #available(iOS 17.0, *) {
            geometryGroup()
        } else {
            transformEffect(.identity)
        }
    }
}

private struct TabBarBadge: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .monospacedDigit()
            .foregroundStyle(.white)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 4)
            .frame(minWidth: 16, minHeight: 16)
            .background(.red, in: Capsule())
            // Grows away from the icon as the text gets longer.
            .alignmentGuide(.trailing) { _ in 8 }
            .alignmentGuide(.top) { $0[.top] + 5 }
    }
}
