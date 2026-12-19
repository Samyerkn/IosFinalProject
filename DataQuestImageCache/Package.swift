// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "DataQuestImageCache",
    platforms: [.iOS(.v16)],
    products: [.library(name: "DataQuestImageCache", targets: ["DataQuestImageCache"])],
    targets: [.target(name: "DataQuestImageCache")]
)
