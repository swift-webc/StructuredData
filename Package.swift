// swift-tools-version: 6.3

import PackageDescription

let package = Package(
    name: "StructuredData",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .library(
            name: "StructuredData",
            targets: [
                "StructuredData",
            ]
        ),
    ],
    targets: [
        .target(
            name: "StructuredData"
        ),
    ]
)
