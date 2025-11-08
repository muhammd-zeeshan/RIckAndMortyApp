// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "UI",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "UI",
            targets: ["UI"]
        ),
    ],
    dependencies: [
        .package(path: "../Models"),
        .package(path: "../Repository"),
        .package(url: "https://github.com/SDWebImage/SDWebImageSwiftUI.git", from: "3.1.4")
    ],
    targets: [
        .target(
            name: "UI",
            dependencies: [
                .product(name: "Models", package: "Models"),
                .product(name: "Repository", package: "Repository"),
                .product(name: "SDWebImageSwiftUI", package: "SDWebImageSwiftUI")
            ]
        ),
    ]
)

