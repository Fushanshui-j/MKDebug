// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MKDebug",
    platforms: [.iOS(.v16)],
    products: [.library(name: "MKDebug", targets: ["MKDebug"])],
    dependencies: [],
    targets: [
        .target(name: "MKDebug", dependencies: [])
    ]
)
