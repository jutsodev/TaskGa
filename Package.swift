// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FocusFlow",
    platforms: [.iOS(.v17)],
    targets: [
        .executableTarget(name: "FocusFlow", path: "FocusFlow")
    ]
)
