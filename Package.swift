// swift-tools-version:6.4
import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "raccoon",
    platforms: [
        .macOS(.v27)
    ],
    products: [
        .library(
            name: "Raccoon",
            targets: ["Raccoon"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/vapor/vapor.git",
            exact: "5.0.0-beta.7"
        ),
        .package(
            url: "https://github.com/BinaryBirds/swift-web-standards.git",
            exact: "1.0.0-beta.4"
        ),
        .package(
            url: "https://github.com/swiftlang/swift-markdown.git",
            from: "0.9.0"
        ),
        .package(
            url: "https://github.com/swiftlang/swift-syntax.git",
            from: "602.0.0"
        ),
    ],
    targets: [
        .macro(
            name: "PreviewMacros",
            dependencies: [
                .product(
                    name: "SwiftSyntaxMacros",
                    package: "swift-syntax"
                ),
                .product(
                    name: "SwiftCompilerPlugin",
                    package: "swift-syntax"
                ),
            ],
            path: "Sources/PreviewMacros"
        ),
        .target(
            name: "Raccoon",
            dependencies: [
                .product(
                    name: "HTML",
                    package: "swift-web-standards"
                ),
                .product(
                    name: "SVG",
                    package: "swift-web-standards"
                ),
                .product(
                    name: "WebBuilders",
                    package: "swift-web-standards"
                ),
                .product(
                    name: "Markdown",
                    package: "swift-markdown"
                ),
            ]
        ),
        .testTarget(
            name: "RaccoonTests",
            dependencies: [
                .target(
                    name: "Raccoon"
                ),
                .product(
                    name: "HTML",
                    package: "swift-web-standards"
                ),
                .product(
                    name: "SGML",
                    package: "swift-web-standards"
                ),
                .product(
                    name: "WebBuilders",
                    package: "swift-web-standards"
                ),
            ],
            path: "Tests/RaccoonTests"
        ),
        .executableTarget(
            name: "Preview",
            dependencies: [
                .target(
                    name: "Raccoon"
                ),
                .target(
                    name: "PreviewMacros"
                ),
                .product(
                    name: "Vapor",
                    package: "vapor"
                ),
                .product(
                    name: "HTML",
                    package: "swift-web-standards"
                ),
                .product(
                    name: "SGML",
                    package: "swift-web-standards"
                ),
                .product(
                    name: "WebBuilders",
                    package: "swift-web-standards"
                ),
            ],
            path: "Sources/Preview"
        ),
        .testTarget(
            name: "PreviewTests",
            dependencies: [.target(name: "Preview")],
            path: "Tests/PreviewTests"
        ),
    ]
)
