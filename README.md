# MercuryFloatingTabBar

[Türkçe dokümantasyon](README_TR.md)

A customizable floating tab bar for SwiftUI. It displays tabs in a floating
capsule, supports native Liquid Glass on iOS 26+, and can smoothly collapse to
an icon-only pill while the user scrolls.

## What it looks like

| iPhone | iPad |
| --- | --- |
| <img src="Media/iphone-demo.gif" alt="MercuryFloatingTabBar running on iPhone" width="220"> | <img src="Media/ipad-demo.gif" alt="MercuryFloatingTabBar running on iPad" width="332"> |

| State | Expected appearance |
| --- | --- |
| Expanded | A wide floating capsule containing each tab's icon and optional title. |
| Compact | A smaller centered pill containing icons only. |
| Scrolling down | Collapses after the configured downward travel distance. |
| Scrolling up | Expands after the configured upward travel distance. |
| Scrolling stops | Keeps its current state; it does not expand or collapse automatically. |

In landscape and on iPad, the expanded bar is capped at 358 points so it keeps
the same proportions as the portrait iPhone presentation.

## Features

- Native Liquid Glass on iOS 26+
- Automatic `.ultraThinMaterial` fallback on iOS 16–25
- A fluid selected-tab indicator on iOS 26+ and a standard indicator on iOS 16–25
- Configurable selected and unselected colors
- Configurable background tint, border, shadow, icon size, and title font
- `.regular` and `.clear` Liquid Glass appearances
- SF Symbols and custom asset images
- Optional titles globally or per tab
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
5. Enter `1.4.0` as the minimum version.
6. Select your application target and click **Add Package**.
7. Add `import MercuryFloatingTabBar` in the Swift files where you use it.

### Add the package in `Package.swift`

```swift
dependencies: [
    .package(
        url: "https://github.com/erdncyz/MercuryFloatingTabBar.git",
        from: "1.4.0"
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
With the `from: "1.4.0"` rule, Xcode can install compatible `1.x.x` releases.
A future `2.0.0` release must be selected explicitly because it may contain
breaking API changes.

## Complete integration example

The same `TabBarScrollState` instance must be attached to the scroll view and
passed to `FloatingTabBar`.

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
    @StateObject private var tabBarScrollState = TabBarScrollState()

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
        ZStack(alignment: .bottom) {
            tabContent
                .minimizesTabBar(tabBarScrollState)

            FloatingTabBar(
                selection: $selection,
                tabs: tabs,
                scrollState: tabBarScrollState,
                style: tabBarStyle
            )
            .padding(.bottom, 8)
        }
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
            .padding(.bottom, 110)
        }
    }
}
```

If you do not need scroll minimization, omit `.minimizesTabBar(...)` and the
`scrollState` argument:

```swift
FloatingTabBar(selection: $selection, tabs: tabs, style: tabBarStyle)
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

Or omit the title for one specific item:

```swift
FloatingTabItem(id: AppTab.search, systemImage: "magnifyingglass")
```

## Colors and styling

Every visual option is available through `FloatingTabBarStyle`.

| Property | Default | Effect |
| --- | --- | --- |
| `selectedColor` | Light gray | Selected icon and title color. |
| `unselectedColor` | Gray | Unselected icon and title color. |
| `selectedIndicatorColor` | 14% white | Tint of the selected tab's capsule indicator. |
| `backgroundColor` | `.clear` | Tints Liquid Glass on iOS 26+ and overlays the material fallback on older iOS versions. |
| `borderColor` | Subtle white | Fallback capsule border color on iOS 16–25. |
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

## Minimize-on-scroll behavior

```swift
@StateObject private var scrollState = TabBarScrollState(
    expandThreshold: 4,
    collapseThreshold: 24,
    upwardExpansionDistance: 6
)
```

- `expandThreshold`: Re-expands the bar near the top of the scroll view.
- `collapseThreshold`: Downward travel required to collapse the expanded bar.
- `upwardExpansionDistance`: Upward travel required to expand the compact bar.
- At the bottom of the scroll view, the bar expands with the configured transition and stays expanded.
- When scrolling stops, the current state is preserved.
- Small direction changes reset accumulated travel and help prevent flicker.

Attach the modifier to the actual `ScrollView` or `List`, not to an unrelated
parent view:

```swift
ScrollView {
    LazyVStack {
        content

        Color.clear
            .frame(height: 1)
            .tabBarBottomAnchor(scrollState)
    }
}
.minimizesTabBar(scrollState)
```

Using `tabBarBottomAnchor(_:)` on the final content element makes its visibility
the authoritative bottom signal and prevents elastic overscroll from toggling
the tab bar.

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

## Troubleshooting

### The bar does not collapse

- Confirm the device runs iOS 18 or later.
- Attach `.minimizesTabBar(scrollState)` directly to the scrolling view.
- Pass the exact same `scrollState` instance to `FloatingTabBar`.
- Ensure the content is tall enough to scroll.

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
| `FloatingTabBar` | Floating capsule view and selection binding. |
| `FloatingTabItem` | Tab identifier, optional title, and normal/selected icons. |
| `FloatingTabBarStyle` | Colors, typography, Liquid Glass, and animations. |
| `FloatingTabBarLiquidGlassStyle` | `.regular` and `.clear` glass choices. |
| `TabBarScrollState` | Direction-aware compact/expanded state. |
| `View.minimizesTabBar(_:)` | Connects scroll geometry to the state. |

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


### Side placement in landscape

`placement` accepts `.bottom` (default), `.leading`, or `.trailing`. Side placement stacks tabs vertically while retaining selection, glass effects, and scroll minimization. Align the parent with the same `placement.alignment`. The demo saves the Bottom / Left / Right preference for landscape and keeps the bar at the bottom in portrait.

```swift
GeometryReader { geometry in
    let placement: FloatingTabBarPlacement = geometry.size.width > geometry.size.height
        ? .trailing : .bottom

    ZStack(alignment: placement.alignment) {
        content
        FloatingTabBar(
            selection: $selection,
            tabs: tabs,
            scrollState: scrollState,
            placement: placement
        )
        .padding(placement.isVertical ? .horizontal : .bottom, 8)
    }
}
```

The demo overlays the side bar on the content without reserving a sidebar column. It expands and contracts vertically around its center, and also narrows to fit the icons in compact mode. Leading and trailing follow the interface layout direction, including right-to-left interfaces.


On iOS 26 and later with Liquid Glass enabled, a native `UISegmentedControl` beneath the SwiftUI icons handles touch and scrubbing. It runs horizontally at the bottom and vertically at either side. This is a system selection control with custom visuals, not a standard `TabView`. Earlier iOS versions and configurations with Liquid Glass disabled use the custom drag fallback. Visual and interaction validation of the native control is still pending.
