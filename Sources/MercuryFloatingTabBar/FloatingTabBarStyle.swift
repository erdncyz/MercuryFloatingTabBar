//
//  FloatingTabBarStyle.swift
//  MercuryFloatingTabBar
//

import SwiftUI


public struct FloatingTabBarStyle {

    public var selectedColor: Color

    public var unselectedColor: Color

    public var backgroundColor: Color

    public var borderColor: Color

    public var borderWidth: CGFloat

    public var shadowColor: Color

    public var shadowRadius: CGFloat

    public var iconSize: CGFloat

    public var titleFont: Font

    public var usesLiquidGlassWhenAvailable: Bool

    public init(
        selectedColor: Color = Color(white: 0.85),
        unselectedColor: Color = Color(white: 0.5),
        backgroundColor: Color = .clear,
        borderColor: Color = Color(white: 0.96).opacity(0.14),
        borderWidth: CGFloat = 1,
        shadowColor: Color = .black.opacity(0.35),
        shadowRadius: CGFloat = 16,
        iconSize: CGFloat = 26,
        titleFont: Font = .system(size: 10, weight: .medium),
        usesLiquidGlassWhenAvailable: Bool = true
    ) {
        self.selectedColor = selectedColor
        self.unselectedColor = unselectedColor
        self.backgroundColor = backgroundColor
        self.borderColor = borderColor
        self.borderWidth = borderWidth
        self.shadowColor = shadowColor
        self.shadowRadius = shadowRadius
        self.iconSize = iconSize
        self.titleFont = titleFont
        self.usesLiquidGlassWhenAvailable = usesLiquidGlassWhenAvailable
    }

    public static let `default` = FloatingTabBarStyle()
}
