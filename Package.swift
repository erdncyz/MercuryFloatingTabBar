import PackageDescription

let package = Package(
    name: "MercuryFloatingTabBar",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "MercuryFloatingTabBar",
            targets: ["MercuryFloatingTabBar"]
        )
    ],
    targets: [
        .target(
            name: "MercuryFloatingTabBar"
        ),
        .testTarget(
            name: "MercuryFloatingTabBarTests",
            dependencies: ["MercuryFloatingTabBar"]
        )
    ]
)
