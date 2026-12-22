// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TeamLeadDesk",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "TeamLeadDesk", targets: ["TeamLeadDesk"])
    ],
    targets: [
        .executableTarget(
            name: "TeamLeadDesk",
            path: "Sources/TeamLeadDesk"
        )
    ]
)
