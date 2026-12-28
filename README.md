# MercuryFloatingTabBar

[Türkçe dokümantasyon](README_TR.md)

A customizable floating tab bar for SwiftUI. It displays tabs in a floating
capsule, supports native Liquid Glass on iOS 26+, finds its own place on iPhone,
iPad and iPhone Duo, and can smoothly collapse to an icon-only pill while the
user scrolls.

## What it looks like

| iPhone | iPad |
| --- | --- |
| <img src="Media/iphone-demo.gif" alt="MercuryFloatingTabBar running on iPhone" width="220"> | <img src="Media/ipad-demo.gif" alt="MercuryFloatingTabBar running on iPad" width="332"> |

| iPhone Duo, closed | iPhone Duo, open |
| --- | --- |
| <img src="Media/iphone-duo-closed-demo.gif" alt="MercuryFloatingTabBar beside the content on a closed iPhone Duo" width="220"> | <img src="Media/iphone-duo-open-demo.gif" alt="MercuryFloatingTabBar beside the content on an open iPhone Duo" width="332"> |

| State | Expected appearance |
| --- | --- |
| Expanded | A wide floating capsule containing each tab's icon and optional title. |
| Compact | A smaller centered pill containing icons only. |
| Scrolling down | Collapses after the configured downward travel distance. |
| Scrolling up | Expands after the configured upward travel distance. |
| Selecting another tab | Expands. |
| Scrolling stops | Keeps its current state; it does not expand or collapse automatically. |

At the bottom of an iPad, the expanded bar is as wide as on a portrait iPhone.
From six tabs on it grows with every tab, as far as its window allows.

## Features

- Native Liquid Glass on iOS 26+
- Automatic `.ultraThinMaterial` fallback on iOS 16–25
- Finds its place on iPhone, iPad and iPhone Duo, in every orientation and window size
- Content scrolls clear of the bar, also inside `NavigationStack`,
  `NavigationSplitView` and UIKit screens
- Selection by tapping, or by sliding a finger along the bar. On iOS 26+ the
  system's own glass lens follows the finger
- Configurable selected and unselected colors
- Configurable background tint, border, shadow, icon size, and title font
- `.regular` and `.clear` Liquid Glass appearances
- SF Symbols and custom asset images
- Optional titles globally or per tab
- Badges
- VoiceOver, large text, Reduce Motion, Increase Contrast and right-to-left support
- Smooth, customizable collapse and expansion animations
- Direction-aware minimize-on-scroll behavior on iOS 18+
- Generic tab identifiers using any `Hashable` type
- No third-party dependencies

## Requirements

- iOS 16.0+
- Swift 5.9+
- Xcode with the iOS 26 SDK (required to compile the Liquid Glass API)

| Capability | Availability |
| --- | --- |
| Floating tab bar | iOS 16+ |
| Minimize on scroll | iOS 18+ |
| Native Liquid Glass | iOS 26+ |
| Material fallback | iOS 16–25 |
| Bar strip and fold of iPhone Duo | iOS 27.1+, built with the iOS 27.1 SDK or later |

The package compiles for iOS 16+. Newer visual APIs are guarded by availability
checks and degrade gracefully on older versions.

## Installation

### Add the package in Xcode

1. Open your app project in Xcode.
2. Select **File → Add Package Dependencies…**.
3. Paste this repository URL:

   ```text
   https://github.com/erdncyz/MercuryFloatingTabBar.git
   ```

4. For **Dependency Rule**, select **Up to Next Major Version**.
5. Enter `1.5.0` as the minimum version.
6. Select your application target and click **Add Package**.
7. Add `import MercuryFloatingTabBar` in the Swift files where you use it.

### Add the package in `Package.swift`

```swift
dependencies: [
    .package(
        url: "https://github.com/erdncyz/MercuryFloatingTabBar.git",
        from: "1.5.0"
    )
],
targets: [
    .target(
        name: "YourApp",
        dependencies: ["MercuryFloatingTabBar"]
    )
]
```

### Update the package

In Xcode, select **File → Packages → Update to Latest Package Versions**.
With the `from: "1.5.0"` rule, Xcode can install compatible `1.x.x` releases.
A future `2.0.0` release must be selected explicitly because it may contain
breaking API changes.

## Complete integration example

`floatingTabBar` puts the bar in the right place on every device and lets the
content scroll clear of it. `minimizesTabBar` on the scroll view inside makes the
bar compact while people scroll down.

```swift
import SwiftUI
import MercuryFloatingTabBar

enum AppTab: Hashable {
    case home
    case search
    case favorites
    case profile
}

struct ContentView: View {
    @State private var selection: AppTab = .home

    private let tabs: [FloatingTabItem<AppTab>] = [
        FloatingTabItem(
            id: .home,
            title: "Home",
            systemImage: "house",
            selectedSystemImage: "house.fill"
        ),
        FloatingTabItem(
            id: .search,
            title: "Search",
            systemImage: "magnifyingglass"
        ),
        FloatingTabItem(
            id: .favorites,
            title: "Favorites",
            systemImage: "heart",
            selectedSystemImage: "heart.fill"
        ),
        FloatingTabItem(
            id: .profile,
            title: "Profile",
            systemImage: "person",
            selectedSystemImage: "person.fill"
        )
    ]

    private let tabBarStyle = FloatingTabBarStyle(
        selectedColor: .white,
        unselectedColor: .white.opacity(0.55),
        selectedIndicatorColor: .white.opacity(0.14),
        backgroundColor: .indigo.opacity(0.24),
        borderColor: .white.opacity(0.16),
        borderWidth: 1,
        shadowColor: .black.opacity(0.3),
        shadowRadius: 16,
        iconSize: 26,
        titleFont: .system(size: 10, weight: .medium),
        showsTitles: true,
        usesLiquidGlassWhenAvailable: true,
        liquidGlassStyle: .regular
    )

    var body: some View {
        tabContent
            .floatingTabBar(selection: $selection, tabs: tabs, style: tabBarStyle)
    }

    private var tabContent: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(0..<40, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 18)
                        .fill(.indigo.opacity(0.12))
                        .frame(height: 120)
                        .overlay(Text("Row \(index)"))
                }
            }
            .padding(16)
        }
        .minimizesTabBar()
    }
}
```

If you do not need scroll minimization, omit `.minimizesTabBar()`.

## Placement

### Automatic

Without a `placement`, the bar picks the best place for the device and moves along
when the device is turned, folded, or its window is resized. Neither the bar nor
your content is rebuilt.

| Device | Place of the bar |
| --- | --- |
| iPhone in portrait, iPad | Centered at the bottom. |
| iPhone in landscape | On the trailing side, clear of the Dynamic Island. |
| iPhone Duo, where the system stacks its bars beside the content | In the same strip, clear of the camera. The bar shows icons only; the titles appear while a finger rests on it. |
| iPhone Duo in any other pose | Centered at the bottom. |

### Fixed

```swift
content
    .floatingTabBar(selection: $selection, tabs: tabs, placement: .leading)
```

`placement` accepts `.bottom`, `.leading` and `.trailing`. A fixed bar still keeps
clear of the camera, and of the fold while an iPhone Duo is partly folded. Leading
and trailing follow the interface direction, including right-to-left interfaces.

### Hiding the bar

Detail screens often need the whole screen. The bar slides off its own edge, and
the content takes its room:

```swift
NavigationStack(path: $path) {
    content
}
.floatingTabBar(selection: $selection, tabs: tabs, isHidden: !path.isEmpty)
```

### Content beside the bar

The bar adds its room to the safe area of the content, so the last row scrolls
clear of it. That includes lists in a `NavigationStack`, a `NavigationSplitView`,
a paged `TabView`, or a UIKit screen of your own. The keyboard covers the bar
instead of pushing it up.

One place belongs to the system: on an iPhone in portrait, and in the strip of an
iPhone Duo, iOS 26 and later put bottom toolbars and the default search field of a
`NavigationStack` at the very bottom, whatever the safe area says, and so behind the
bar. Use toolbar items at the top and
`.searchable(text: $text, placement: .navigationBarDrawer(displayMode: .always))`,
or hide the bar on that screen.

The strip of an iPhone Duo also holds the back button and the toolbar of a
navigation bar. Up to four tabs leave room for a back button and two more buttons in
every pose. A screen that needs more can keep its toolbar beside the title:

```swift
.toolbar {
    ToolbarItemGroup {
        // Your buttons
    }
    .axisBehavior(.horizontalOnly) // iOS 27.1+
}
```

### Positioning the bar yourself

`FloatingTabBar` is the bar on its own. Your layout then picks the place and keeps
the content clear of the bar, and the same `TabBarScrollState` connects the two:

```swift
ZStack(alignment: placement.alignment) {
    content
        .minimizesTabBar(scrollState)

    FloatingTabBar(
        selection: $selection,
        tabs: tabs,
        scrollState: scrollState,
        placement: placement
    )
    .padding(placement.isVertical ? .horizontal : .bottom, 8)
}
```

## Creating tab items

### SF Symbols

```swift
FloatingTabItem(
    id: AppTab.home,
    title: "Home",
    systemImage: "house",
    selectedSystemImage: "house.fill"
)
```

`selectedSystemImage` is optional. When omitted, the same symbol is used for
selected and unselected states.

### Custom image assets

Add images to your app's asset catalog, then pass them as SwiftUI `Image`
values:

```swift
FloatingTabItem(
    id: AppTab.profile,
    title: "Profile",
    icon: Image("profile-outline"),
    selectedIcon: Image("profile-filled")
)
```

Icons use template rendering. Their colors come from `selectedColor` and
`unselectedColor`, so monochrome template assets produce the best result.

### Icon-only tabs

Hide every title with the style:

```swift
let style = FloatingTabBarStyle(showsTitles: false)
```

Or omit the title for one specific item. Give it an `accessibilityLabel`, so that
VoiceOver can name it:

```swift
FloatingTabItem(
    id: AppTab.search,
    systemImage: "magnifyingglass",
    accessibilityLabel: "Search"
)
```

### Badges

```swift
FloatingTabItem(id: AppTab.inbox, title: "Inbox", systemImage: "tray", badge: "3")
```

Keep the text short, for example `"99+"`. `nil` hides the badge.

### Tapping the selected tab again

```swift
content
    .floatingTabBar(selection: $selection, tabs: tabs) { tab in
        // Scroll to the top, or go back to the first screen of the tab.
    }
```

On some iOS versions, SwiftUI ignores the `scrollTo` of a `ScrollViewReader` while
the list is still gliding.

## Colors and styling

Every visual option is available through `FloatingTabBarStyle`.

| Property | Default | Effect |
| --- | --- | --- |
| `selectedColor` | Near black in light appearance, light gray in dark | Selected icon and title color. |
| `unselectedColor` | Medium gray | Unselected icon and title color. |
| `selectedIndicatorColor` | 8% black in light appearance, 14% white in dark | Tint of the selected tab's capsule indicator. |
| `backgroundColor` | `.clear` | Tints Liquid Glass on iOS 26+ and overlays the material fallback on older iOS versions. |
| `borderColor` | Subtle black or white | Fallback capsule border color. |
| `borderWidth` | `1` | Fallback capsule border width. |
| `shadowColor` | Black at 35% | Fallback shadow color. |
| `shadowRadius` | `16` | Fallback shadow softness. |
| `iconSize` | `26` | Icon width and height in points. |
| `titleFont` | 10 pt medium | Tab title font. |
| `showsTitles` | `true` | Shows titles while expanded. Compact mode is always icon-only. |
| `usesLiquidGlassWhenAvailable` | `true` | Uses native Liquid Glass on iOS 26+. |
| `liquidGlassStyle` | `.regular` | Selects `.regular` or `.clear` glass. |
| `compactAnimation` | Smooth spring | Animation used while collapsing. |
| `expandAnimation` | Slower smooth spring | Animation used while expanding. |
| `selectionAnimation` | Quick spring | Animation used while the selection moves to another tab. |
| `placementAnimation` | Smooth spring | Animation used when your app changes `placement`, `isHidden` or the number of tabs. |

The default colors adapt to light and dark appearance and to Increase Contrast. If
your app supports both appearances, use adaptive colors of your own as well, for
example from an asset catalog.

Use translucent background colors for natural-looking glass. Fully opaque
colors can hide much of the material or glass character.

### Dark neutral glass

Expected result: a neutral dark translucent capsule, bright selected content,
and subdued unselected content.

```swift
let style = FloatingTabBarStyle(
    selectedColor: .white,
    unselectedColor: .white.opacity(0.5),
    backgroundColor: .black.opacity(0.18),
    liquidGlassStyle: .regular
)
```

### Colored glass

Expected result: a blue-tinted glass capsule. Content behind the bar remains
visible and contributes to the glass appearance.

```swift
let style = FloatingTabBarStyle(
    selectedColor: .white,
    unselectedColor: .white.opacity(0.6),
    backgroundColor: .blue.opacity(0.25),
    liquidGlassStyle: .regular
)
```

### Light and highly transparent glass

Expected result: a lighter surface with more of the underlying content visible.
This works best over colorful or image-based content.

```swift
let style = FloatingTabBarStyle(
    selectedColor: .primary,
    unselectedColor: .secondary,
    backgroundColor: .white.opacity(0.08),
    liquidGlassStyle: .clear
)
```

### Disable Liquid Glass

This forces the material fallback on every supported iOS version:

```swift
let style = FloatingTabBarStyle(
    backgroundColor: .purple.opacity(0.2),
    usesLiquidGlassWhenAvailable: false
)
```

## Liquid Glass behavior

| Configuration | iOS 26+ appearance | iOS 16–25 appearance |
| --- | --- | --- |
| `.regular` | More pronounced refraction and a denser frosted-glass look. | `.ultraThinMaterial` fallback. |
| `.clear` | Lighter and more transparent; background content is more visible. | `.ultraThinMaterial` fallback. |
| `backgroundColor` | Applied as the native glass tint. | Drawn as a translucent color over the material. |
| Liquid Glass disabled | `.ultraThinMaterial` fallback. | `.ultraThinMaterial` fallback. |

Liquid Glass is rendered by the operating system, so its exact brightness,
refraction, and contrast adapt to the content behind the bar, the current color
scheme, accessibility settings, and the iOS version.

The lens under the finger comes from a native `UISegmentedControl` that lies
unseen on top of the SwiftUI icons. It bends and magnifies them like the system tab
bar does. Without Liquid Glass, and with Reduce Motion, a plain capsule marks the
tab under the finger instead.

## Minimize-on-scroll behavior

Attach the modifier to the actual `ScrollView` or `List`, not to an unrelated
parent view. It finds the bar that `floatingTabBar` adds around it:

```swift
ScrollView {
    content
}
.minimizesTabBar()
```

To change the thresholds, or to read `isCompact` and `isAtScrollBottom` in your own
views, create the state yourself:

```swift
@State private var scrollState = TabBarScrollState(
    expandThreshold: 4,
    collapseThreshold: 24,
    upwardExpansionDistance: 6
)

content
    .floatingTabBar(selection: $selection, tabs: tabs, scrollState: scrollState)
```

- `expandThreshold`: Re-expands the bar near the top of the scroll view.
- `collapseThreshold`: Downward travel required to collapse the expanded bar.
- `upwardExpansionDistance`: Upward travel required to expand the compact bar.
- At the end of the content, the bar expands with the configured transition and stays expanded.
- Selecting another tab expands the bar as well, because that tab may have nothing to scroll.
- When scrolling stops, the current state is preserved.
- Small direction changes reset accumulated travel and help prevent flicker.

Keep the state in `@State` rather than `@StateObject`: then only the bar redraws
when it changes size, not the whole view that owns it. Observe it with
`@ObservedObject` in the views that need its values.

To expand the bar before the end of the content, mark the view that should do it:

```swift
ScrollView {
    LazyVStack {
        content

        footer
            .tabBarBottomAnchor(scrollState)
    }
}
.minimizesTabBar(scrollState)
```

Minimize-on-scroll uses iOS 18 scroll geometry APIs. On iOS 16 and 17, the
modifier safely leaves the bar expanded.

## Custom animations

```swift
let style = FloatingTabBarStyle(
    compactAnimation: .spring(
        response: 0.48,
        dampingFraction: 0.88,
        blendDuration: 0.15
    ),
    expandAnimation: .spring(
        response: 0.62,
        dampingFraction: 0.9,
        blendDuration: 0.2
    )
)
```

Increase `response` for a slower transition. Increase `dampingFraction` toward
`1` to reduce bounce.

## Accessibility

- VoiceOver reads the name, the badge and the selected state of every tab.
- The titles in the bar stay small. With very large text sizes, a resting finger
  shows the tab enlarged, like in the system tab bar.
- With Reduce Motion, the bar changes its size, place and selection without
  animation.
- Reduce Transparency and Increase Contrast change the glass, the material and the
  default colors.

## Troubleshooting

### The bar does not collapse

- Confirm the device runs iOS 18 or later.
- Attach `.minimizesTabBar()` directly to the scrolling view, inside the content of
  `floatingTabBar`.
- With `FloatingTabBar`, pass the exact same `scrollState` instance to the bar and to
  `.minimizesTabBar(scrollState)`.
- Ensure the content is tall enough to scroll.

### A bottom toolbar or search field is behind the bar

See [Content beside the bar](#content-beside-the-bar).

### Liquid Glass is not visible

- Native Liquid Glass requires iOS 26 or later.
- Confirm `usesLiquidGlassWhenAvailable` is `true`.
- Use `.regular` for a more visible effect.
- Place visual content behind the bar; glass is subtle over a flat background.
- Avoid a fully opaque `backgroundColor`.

### The background color is too strong

Use a lower opacity, commonly between `0.08` and `0.30`:

```swift
backgroundColor: .indigo.opacity(0.18)
```

### Custom icons lose their original colors

This is expected because icons use template rendering. Use monochrome assets
and control their tint with `selectedColor` and `unselectedColor`.

## API overview

| Type | Purpose |
| --- | --- |
| `View.floatingTabBar(selection:tabs:…)` | Adds the bar in the right place and keeps the content clear of it. |
| `FloatingTabBar` | The bar on its own, for layouts that position it themselves. |
| `FloatingTabItem` | Tab identifier, optional title and badge, and normal/selected icons. |
| `FloatingTabBarPlacement` | `.bottom`, `.leading` and `.trailing`. |
| `FloatingTabBarStyle` | Colors, typography, Liquid Glass, and animations. |
| `FloatingTabBarLiquidGlassStyle` | `.regular` and `.clear` glass choices. |
| `TabBarScrollState` | Direction-aware compact/expanded state. |
| `View.minimizesTabBar()` | Makes the bar compact while this scroll view scrolls down. |
| `View.tabBarBottomAnchor(_:)` | Expands the bar as soon as this view is visible. |

## Demo and tests

Open `MercuryFloatingTabBar.xcworkspace`, select the `MercuryFloatingTabBarDemo`
scheme and an iOS simulator, and run it. The same scheme runs the unit tests of the
package and the UI tests of the demo:

```bash
xcodebuild test \
    -workspace MercuryFloatingTabBar.xcworkspace \
    -scheme MercuryFloatingTabBarDemo \
    -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Versioning and releases

MercuryFloatingTabBar follows semantic versioning:

- Patch (`1.0.1`) for backward-compatible bug fixes.
- Minor (`1.1.0`) for backward-compatible features.
- Major (`2.0.0`) for breaking API changes.

Maintainers can publish a release from **Actions → Release → Run workflow** by
selecting `patch`, `minor`, or `major`. Normal commits do not automatically
publish a new package version.

## License

Released under the MIT License. See [LICENSE](LICENSE).
