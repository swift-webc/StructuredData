// swift-tools-version: 6.3

import PackageDescription

let package = Package(
    name: "StructuredDataTests",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .executable(
            name: "t_structureddata",
            targets: [
                "StructuredDataTests",
            ]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/swift-tooling/TestFlows.git",
            branch: "master"
        ),
        .package(path: ".."),
    ],
    targets: [
        .executableTarget(
            name: "StructuredDataTests",
            dependencies: [
                .product(name: "StructuredData", package: "StructuredData"),
                .product(name: "TestFlows", package: "TestFlows"),
            ]
        ),
    ]
)
