# MercuryFloatingTabBar

A modern **floating tab bar** for SwiftUI. It renders your tabs inside a
capsule that floats above your content and can automatically shrink into a
compact, icon-only pill as the user scrolls.

The component is fully generic and framework-agnostic — tabs, colors and icons
are all injected by you, so there are **no asset-catalog or design-system
dependencies**.

## Features

- 🫧 Floating capsule tab bar with a modern look
- 📜 Optional *minimize-on-scroll* behaviour (iOS 18+)
- 🧊 Automatic Liquid Glass background on iOS 26+, `.ultraThinMaterial` fallback
- 🎨 Fully themeable via `FloatingTabBarStyle`
- 🖼️ Works with SF Symbols or your own `Image` assets
- 🧩 Generic over any `Hashable` tab identifier
- ✅ Zero third-party dependencies

## Requirements

- iOS 16.0+
- Swift 5.9+

> The minimize-on-scroll modifier requires iOS 18+ and the Liquid Glass
> background requires iOS 26+; both degrade gracefully on older versions.

## Installation

### Swift Package Manager

Add the package in Xcode via **File → Add Package Dependencies…** using this
repository's URL, or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/erdncyz/MercuryFloatingTabBar.git", from: "1.0.0")
]
```

Then add `"MercuryFloatingTabBar"` to your target's dependencies.

Xcode can discover newer compatible releases through the repository's semantic
version tags. Use **File → Packages → Update to Latest Package Versions** to
update an installed package.

## Usage

```swift
import SwiftUI
import MercuryFloatingTabBar

enum Tab: Hashable { case home, search, reels, profile }

struct ContentView: View {
    @State private var selection: Tab = .home
    @StateObject private var scrollState = TabBarScrollState()

    private let tabs: [FloatingTabItem<Tab>] = [
        FloatingTabItem(id: .home,    title: "Home",    systemImage: "house",           selectedSystemImage: "house.fill"),
        FloatingTabItem(id: .search,  title: "Search",  systemImage: "magnifyingglass"),
        FloatingTabItem(id: .reels,   title: "Reels",   systemImage: "play.rectangle",  selectedSystemImage: "play.rectangle.fill"),
        FloatingTabItem(id: .profile, title: "Profile", systemImage: "person",          selectedSystemImage: "person.fill")
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                // your content
            }
            .minimizesTabBar(scrollState) // shrinks the bar while scrolling (iOS 18+)

            FloatingTabBar(selection: $selection, tabs: tabs, scrollState: scrollState)
        }
    }
}
```

### Using your own image assets

```swift
FloatingTabItem(
    id: Tab.home,
    title: "Home",
    icon: Image("HomeIcon"),
    selectedIcon: Image("HomeIconFilled")
)
```

Icons are rendered in template mode and tinted with the style's
`selectedColor` / `unselectedColor`.

## Theming

Pass a `FloatingTabBarStyle` to customise colors, fonts, icon size and the
background treatment. `backgroundColor` tints Liquid Glass on iOS 26+ and the
material fallback on older versions:

```swift
let style = FloatingTabBarStyle(
    selectedColor: .white,
    unselectedColor: .gray,
    backgroundColor: .blue.opacity(0.22),
    iconSize: 28,
    titleFont: .system(size: 11, weight: .medium),
    showsTitles: true,
    usesLiquidGlassWhenAvailable: true,
    liquidGlassStyle: .regular, // or .clear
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

FloatingTabBar(selection: $selection, tabs: tabs, scrollState: scrollState, style: style)
```

Use `showsTitles: false` for an always icon-only bar. You can also omit a title
for an individual item:

```swift
FloatingTabItem(id: Tab.home, systemImage: "house")
```

## Minimize-on-scroll

`TabBarScrollState` drives the compact layout. Share a single instance between
the bar and your scrollable content:

```swift
@StateObject private var scrollState = TabBarScrollState(
    expandThreshold: 4,   // scroll offset below which the bar re-expands
    collapseThreshold: 24, // scroll offset above which the bar collapses
    upwardExpansionDistance: 6 // upward travel that re-expands the bar
)
```

While compact, the bar expands after enough upward movement. When scrolling
comes to rest, the bar keeps its current state instead of changing on its own.

Attach `.minimizesTabBar(scrollState)` to the `ScrollView` (or `List`) and pass
the same `scrollState` to the `FloatingTabBar`. If you don't need this
behaviour, simply omit the `scrollState` argument.

## API Overview

| Type | Purpose |
| --- | --- |
| `FloatingTabBar` | The floating capsule tab bar view. |
| `FloatingTabItem` | Describes a single tab (id, title, icons). |
| `FloatingTabBarStyle` | Visual configuration (colors, fonts, background). |
| `TabBarScrollState` | Observable state powering minimize-on-scroll. |
| `View.minimizesTabBar(_:)` | Modifier that feeds scroll offset into the state. |

## License

Released under the MIT License. See [LICENSE](LICENSE).

## Releasing

Stable versions follow semantic versioning:

- **Patch** (`1.0.1`) for backward-compatible bug fixes.
- **Minor** (`1.1.0`) for backward-compatible features.
- **Major** (`2.0.0`) for breaking API changes.

After pushing release-ready changes to `main`, open the repository's
**Actions → Release → Run workflow**, then select `patch`, `minor`, or `major`.
The workflow calculates the next version, pushes its Git tag, and creates a
GitHub Release with generated release notes.
