import SwiftUI
import UIKit

/// What the system enlarges for people who use very large text.
struct TabLargeContent {
    let title: String
    let icon: Image
}

/// Shows the tab under a resting finger enlarged, like the system tab bar does. The
/// titles in the bar itself stay small at every text size.
@MainActor
final class TabLargeContentViewer: NSObject, UILargeContentViewerInteractionDelegate {
    var tabs: [TabLargeContent] = []
    var index: (CGPoint) -> Int? = { _ in nil }
    /// The viewer takes the touch over, so it also has to finish it.
    var onSelect: (Int) -> Void = { _ in }

    func attach(to view: UIView) {
        view.addInteraction(UILargeContentViewerInteraction(delegate: self))
    }

    func largeContentViewerInteraction(
        _ interaction: UILargeContentViewerInteraction, itemAt point: CGPoint
    ) -> (any UILargeContentViewerItem)? {
        guard let index = index(point), tabs.indices.contains(index) else { return nil }
        return TabLargeContentItem(index: index, content: tabs[index])
    }

    func largeContentViewerInteraction(
        _ interaction: UILargeContentViewerInteraction,
        didEndOn item: (any UILargeContentViewerItem)?, at point: CGPoint
    ) {
        if let item = item as? TabLargeContentItem { onSelect(item.index) }
    }
}

private final class TabLargeContentItem: NSObject, UILargeContentViewerItem {
    let index: Int
    let largeContentTitle: String?
    let largeContentImage: UIImage?
    let showsLargeContentViewer = true
    let scalesLargeContentImage = true
    let largeContentImageInsets = UIEdgeInsets.zero

    @MainActor
    init(index: Int, content: TabLargeContent) {
        self.index = index
        largeContentTitle = content.title
        let renderer = ImageRenderer(
            content: content.icon.renderingMode(.template).resizable().scaledToFit().frame(width: 80, height: 80)
        )
        renderer.scale = 3
        largeContentImage = renderer.uiImage?.withRenderingMode(.alwaysTemplate)
    }
}
