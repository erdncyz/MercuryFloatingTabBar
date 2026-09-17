//
//  FloatingTabBarStyle.swift
//  MercuryFloatingTabBar
//

import SwiftUI

/// The strength of the native Liquid Glass effect used on iOS 26 and later.
public enum FloatingTabBarLiquidGlassStyle: Sendable {
    /// The standard, more pronounced Liquid Glass appearance.
    case regular

    /// A lighter, more transparent Liquid Glass appearance.
    case clear
}

public struct FloatingTabBarStyle {

    public var selectedColor: Color

    public var unselectedColor: Color

    /// The tint of the selected tab indicator.
    public var selectedIndicatorColor: Color

    public var backgroundColor: Color

    public var borderColor: Color

    public var borderWidth: CGFloat

    public var shadowColor: Color

    public var shadowRadius: CGFloat

    public var iconSize: CGFloat

    public var titleFont: Font

    /// Controls whether tab titles are visible while the bar is expanded.
    public var showsTitles: Bool

    public var usesLiquidGlassWhenAvailable: Bool

    public var liquidGlassStyle: FloatingTabBarLiquidGlassStyle

    /// The animation used when the bar expands or collapses.
    public var compactAnimation: Animation

    /// The animation used when the bar expands after upward scrolling.
    public var expandAnimation: Animation

    /// The animation used for tab selection, including binding updates.
    public var selectionAnimation: Animation

    /// The animation used when changing the bar's orientation or edge.
    public var placementAnimation: Animation

    public init(
        selectedColor: Color = Color(white: 0.85),
        unselectedColor: Color = Color(white: 0.5),
        selectedIndicatorColor: Color = .white.opacity(0.14),
        backgroundColor: Color = .clear,
        borderColor: Color = Color(white: 0.96).opacity(0.14),
        borderWidth: CGFloat = 1,
        shadowColor: Color = .black.opacity(0.35),
        shadowRadius: CGFloat = 16,
        iconSize: CGFloat = 26,
        titleFont: Font = .system(size: 10, weight: .medium),
        showsTitles: Bool = true,
        usesLiquidGlassWhenAvailable: Bool = true,
        liquidGlassStyle: FloatingTabBarLiquidGlassStyle = .regular,
        compactAnimation: Animation = .spring(
            response: 0.60,
            dampingFraction: 1,
            blendDuration: 0.25
        ),
        expandAnimation: Animation = .spring(
            response: 0.70,
            dampingFraction: 1,
            blendDuration: 0.25
        ),
        selectionAnimation: Animation = .spring(
            response: 0.38, dampingFraction: 0.92, blendDuration: 0.15
        ),
        placementAnimation: Animation = .spring(
            response: 0.56, dampingFraction: 0.94, blendDuration: 0.2
        )
    ) {
        self.selectedColor = selectedColor
        self.unselectedColor = unselectedColor
        self.selectedIndicatorColor = selectedIndicatorColor
        self.backgroundColor = backgroundColor
        self.borderColor = borderColor
        self.borderWidth = borderWidth
        self.shadowColor = shadowColor
        self.shadowRadius = shadowRadius
        self.iconSize = iconSize
        self.titleFont = titleFont
        self.showsTitles = showsTitles
        self.usesLiquidGlassWhenAvailable = usesLiquidGlassWhenAvailable
        self.liquidGlassStyle = liquidGlassStyle
        self.compactAnimation = compactAnimation
        self.expandAnimation = expandAnimation
        self.selectionAnimation = selectionAnimation
        self.placementAnimation = placementAnimation
    }

    public static let `default` = FloatingTabBarStyle()
}
