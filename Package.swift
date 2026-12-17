// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DraftHighlighter",
    platforms: [.macOS(.v12), .iOS(.v15), .tvOS(.v15), .watchOS(.v8)],
    products: [
        .library(name: "DraftHighlighter", targets: ["DraftHighlighter"]),
        .executable(name: "draft-demo", targets: ["DraftDemo"])
    ],
    targets: [
        .target(name: "DraftHighlighter"),
        .executableTarget(name: "DraftDemo", dependencies: ["DraftHighlighter"],
                          resources: [.copy("preview.html")]),
        .testTarget(name: "DraftHighlighterTests", dependencies: ["DraftHighlighter"])
    ]
)
