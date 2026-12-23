// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "Giddyup",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "Giddyup", path: "Sources/Giddyup")
    ]
)
