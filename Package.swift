// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "DropPath",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "DropPath", targets: ["DropPath"])],
    targets: [.executableTarget(name: "DropPath")]
)
