import SwiftUI

/// Tells its content what the bar has to work around, and again on every change.
struct TabBarSurroundingsReader<Content: View>: View {
    @ViewBuilder let content: (TabBarSurroundings) -> Content

    var body: some View {
        // Ignoring only the keyboard keeps the window's own insets readable, so
        // the bar stays where it is while the keyboard covers it.
        GeometryReader { safeArea in
            wholeWindow(insets: safeArea.safeAreaInsets)
                .ignoresSafeArea()
        }
        .ignoresSafeArea(.keyboard)
    }

    @ViewBuilder
    private func wholeWindow(insets: EdgeInsets) -> some View {
        // SwiftUI 8.1 is the first version known to declare the iOS 27.1 regions.
        // Older SDKs leave this branch out and still compile.
        #if canImport(SwiftUI, _version: 8.1) && !targetEnvironment(macCatalyst)
        if #available(iOS 27.1, *) {
            ReservedRegionsReader(insets: insets, content: content)
        } else {
            sizeOnly(insets: insets)
        }
        #else
        sizeOnly(insets: insets)
        #endif
    }

    private func sizeOnly(insets: EdgeInsets) -> some View {
        GeometryReader { window in
            content(TabBarSurroundings(
                size: window.size, safeArea: insets, cornerButtonsHeight: cornerButtonsHeight
            ))
        }
    }

    /// iOS 26 keeps the buttons of a navigation bar in the corner of a landscape
    /// iPhone, whatever the safe area next to them. iOS 27 moves them out of the way.
    private var cornerButtonsHeight: CGFloat {
        if #available(iOS 26, *) { return 68 }
        return 0
    }
}

#if canImport(SwiftUI, _version: 8.1) && !targetEnvironment(macCatalyst)
@available(iOS 27.1, *)
private struct ReservedRegionsReader<Content: View>: View {
    @Environment(\.toolbarVerticalEdge) private var stripEdge
    let insets: EdgeInsets
    let content: (TabBarSurroundings) -> Content

    var body: some View {
        // Regions are only reported to views they touch, so this has to be the
        // reader that covers the whole window.
        GeometryReader { window in
            content(TabBarSurroundings(
                size: window.size,
                safeArea: insets,
                stripEdge: stripEdge,
                occlusions: window.reservedRegions(kind: .occlusion).map(\.frame),
                folds: window.reservedRegions(kind: .division).map(\.frame)
            ))
        }
    }
}
#endif
