import CoreGraphics

/// The bar's sizes in one state. Every cell is equally large, so the bar's size
/// never depends on its titles.
struct TabBarMetrics: Equatable {
    let isVertical: Bool
    let showsTitles: Bool
    /// A cell's size along the bar. Cells shrink when the bar runs out of room.
    let cellLength: CGFloat
    /// The bar's width when vertical. A horizontal bar is as high as its labels.
    let thickness: CGFloat?
    /// The space above and below the labels of a horizontal bar.
    let labelPadding: CGFloat
    /// The space between icon and title.
    let labelSpacing: CGFloat
    /// The room for a title while the bar is expanded. It stays the same in the
    /// compact state, so titles don't change their layout while they fade.
    let titleWidth: CGFloat

    /// - Parameter stripLength: The free length of the system's narrow bar strip, if
    ///   the bar sits there. It only expands there while a finger rests on it.
    init(
        isVertical: Bool, stripLength: CGFloat? = nil, isExpanded: Bool, showsTitles: Bool,
        iconSize: CGFloat, tabCount: Int, isRegularWidth: Bool = false
    ) {
        self.isVertical = isVertical
        self.showsTitles = showsTitles && isExpanded

        if isVertical {
            let compactCell = max(48, iconSize + 16)
            let expandedCell = max(68, iconSize + 36)
            labelPadding = 0
            if let stripLength {
                // The system doesn't know about this bar when it stacks the buttons of a
                // navigation bar above it. In a short strip, smaller cells leave them room.
                let room = (stripLength - Self.stripButtonsLength) / CGFloat(max(tabCount, 1))
                cellLength = isExpanded
                    ? max(58, iconSize + 32)
                    : min(max(room, compactCell - 4), compactCell + 4)
                thickness = isExpanded ? max(84, iconSize + 58) : compactCell
                labelSpacing = 3
                titleWidth = max(84, iconSize + 58) - 8
            } else {
                cellLength = isExpanded ? expandedCell : compactCell
                thickness = cellLength
                labelSpacing = 2
                // Keeps the title inside the round selection's narrower lower part.
                titleWidth = expandedCell * 0.72
            }
        } else {
            let expandedCell = max(Self.expandedWidth / CGFloat(max(tabCount, 1)), 68)
            cellLength = isExpanded ? expandedCell : iconSize + (isRegularWidth ? 40 : 30)
            thickness = nil
            labelPadding = isExpanded ? 8 : (isRegularWidth ? 12 : 10)
            labelSpacing = 4
            titleWidth = expandedCell - Self.titleMargin
        }
    }

    /// Up to five tabs keep the proportions of a portrait iPhone everywhere.
    static let expandedWidth: CGFloat = 346
    /// The space between the titles of a horizontal bar.
    static let titleMargin: CGFloat = 6
    /// A back button and two more buttons in the strip, with the gaps below them.
    static let stripButtonsLength: CGFloat = 172
    /// Close enough for reserving space, which adds a gap of its own.
    static let titleHeight: CGFloat = 12

    func length(tabCount: Int) -> CGFloat { cellLength * CGFloat(tabCount) }

    /// The bar's size across its long axis.
    func thickness(iconSize: CGFloat) -> CGFloat {
        thickness ?? iconSize + (showsTitles ? labelSpacing + Self.titleHeight : 0) + 2 * labelPadding
    }
}
