//
//  FloatingTabItem.swift
//  MercuryFloatingTabBar
//

import SwiftUI

public struct FloatingTabItem<ID: Hashable>: Identifiable {

    public let id: ID

    public let title: String

    public let icon: Image

    public let selectedIcon: Image

    /// Short text on the icon, for example an unread count. `nil` hides the badge.
    public let badge: String?

    /// What VoiceOver reads instead of `title`. Set it for tabs without a title.
    public let accessibilityLabel: String?

    public init(
        id: ID,
        title: String = "",
        icon: Image,
        selectedIcon: Image? = nil,
        badge: String? = nil,
        accessibilityLabel: String? = nil
    ) {
        self.id = id
        self.title = title
        self.icon = icon
        self.selectedIcon = selectedIcon ?? icon
        self.badge = badge
        self.accessibilityLabel = accessibilityLabel
    }

    public init(
        id: ID,
        title: String = "",
        systemImage: String,
        selectedSystemImage: String? = nil,
        badge: String? = nil,
        accessibilityLabel: String? = nil
    ) {
        self.init(
            id: id,
            title: title,
            icon: Image(systemName: systemImage),
            selectedIcon: Image(systemName: selectedSystemImage ?? systemImage),
            badge: badge,
            accessibilityLabel: accessibilityLabel
        )
    }

    /// The tab's name for VoiceOver.
    func accessibilityName(index: Int) -> String {
        accessibilityLabel ?? (title.isEmpty ? "Tab \(index + 1)" : title)
    }
}

extension FloatingTabItem: Sendable where ID: Sendable {}
