// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "VamosAgachar",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "VamosAgachar", targets: ["VamosAgachar"])
    ],
    targets: [
        .executableTarget(
            name: "VamosAgachar",
            path: "Sources/VamosAgachar",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
