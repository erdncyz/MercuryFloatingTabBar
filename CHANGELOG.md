# Changelog

Earlier versions are described on the
[releases page](https://github.com/erdncyz/MercuryFloatingTabBar/releases).

## 1.5.0 – 2026-12-28

### Added

- `floatingTabBar(selection:tabs:…)` puts the bar in the right place on every iPhone and
  iPad and keeps the content clear of it, also inside `NavigationStack`,
  `NavigationSplitView`, a paged `TabView` and UIKit screens. The keyboard covers the bar.
- iPhone Duo: the bar sits in the system's bar strip beside the content, keeps clear of
  the camera and the fold, leaves room for navigation bar buttons, and moves along when the
  device is opened, closed or turned. Needs iOS 27.1 and its SDK.
- `isHidden` slides the bar off the screen, for example on detail screens.
- `onReselect` reports a tap on the selected tab.
- `FloatingTabItem` has a `badge`, and an `accessibilityLabel` for tabs without a title.
- With very large text sizes, a resting finger shows the tab enlarged.
- `minimizesTabBar()` works without a `TabBarScrollState`.
- `FloatingTabBarStyle` and `FloatingTabItem` are `Sendable`.
- Unit and UI tests in the scheme of the demo.

### Changed

- On iOS 26 and later, the system's lens lies on top of the icons and magnifies them. It
  comes to the finger wherever it touches the bar.
- In the material look, a drag can start on any tab, not only on the selected one.
- Taps on the bar and drags along it win against gestures of the views around it. A drag
  across the bar can still scroll, or close a sheet.
- Collapsing, expanding and selecting take less work on the main thread.
- The default colors adapt to light appearance and to Increase Contrast.
- From six tabs on, the expanded bar grows instead of squeezing its tabs.
- The bar expands at the end of the content on its own. `tabBarBottomAnchor(_:)` is only
  needed to expand it earlier.

### Fixed

- On iOS 26 and later, VoiceOver read no names for the tabs.
- The bar stayed compact on a tab that has nothing to scroll. Selecting another tab
  expands it now.
- Moving on to another list with the same `TabBarScrollState`, or jumping back to the top,
  could resize the bar.
- In the material look, touches on the edge of the bar reached the content below it.
- With Liquid Glass, a disabled bar looked like an enabled one.
