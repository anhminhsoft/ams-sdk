// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AMSoftSDK",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [.library(name: "AMSoftSDK", targets: ["AMSoftSDK"])],
    targets: [
        .target(name: "AMSoftSDK", path: "ios/Sources/AMSoftSDK"),
        .testTarget(
            name: "AMSoftSDKTests",
            dependencies: ["AMSoftSDK"],
            path: "ios/Tests/AMSoftSDKTests"
        ),
    ]
)
