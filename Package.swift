// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AMSSDK",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [.library(name: "AMSSDK", targets: ["AMSSDK"])],
    targets: [
        .target(name: "AMSSDK", path: "ios/Sources/AMSSDK"),
        .testTarget(
            name: "AMSSDKTests",
            dependencies: ["AMSSDK"],
            path: "ios/Tests/AMSSDKTests"
        ),
    ]
)
