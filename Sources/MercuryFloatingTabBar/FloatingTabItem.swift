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

    public init(
        id: ID,
        title: String = "",
        icon: Image,
        selectedIcon: Image? = nil
    ) {
        self.id = id
        self.title = title
        self.icon = icon
        self.selectedIcon = selectedIcon ?? icon
    }

    public init(
        id: ID,
        title: String = "",
        systemImage: String,
        selectedSystemImage: String? = nil
    ) {
        self.id = id
        self.title = title
        self.icon = Image(systemName: systemImage)
        self.selectedIcon = Image(systemName: selectedSystemImage ?? systemImage)
    }
}
