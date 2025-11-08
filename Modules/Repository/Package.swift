// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Repository",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "Repository",
            targets: ["Repository"]
        ),
    ],
    dependencies: [
        .package(path: "../Models"),
        .package(path: "../Networking"),
        .package(path: "../Persistence")
    ],
    targets: [
        .target(
            name: "Repository",
            dependencies: [
                .product(name: "Models", package: "Models"),
                .product(name: "Networking", package: "Networking"),
                .product(name: "Persistence", package: "Persistence")
            ],
            linkerSettings: [
                .linkedFramework("Network", .when(platforms: [.iOS]))
            ]
        ),
    ]
)

