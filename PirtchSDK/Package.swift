// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let publicLibraryTargets = [
    "CoreDataStack",
    "PirtchAsset",
    "PirtchCommon",
    "PirtchCore",
    "PirtchExtension",
    "PirtchLocalization",
    "PirtchSDK",
    "PirtchUI",
]

let package = Package(
    name: "PirtchSDK",
    defaultLocalization: "en",
    platforms: [
        .iOS("18.0"),
    ],
    products: [
        // Static Library
        .library(
            name: "PirtchSDK",
            targets: publicLibraryTargets
        ),
        // Dynamic Library
        .library(
            name: "PirtchSDKDynamic",
            type: .dynamic,
            targets: publicLibraryTargets
        )
    ],
    dependencies: [
        .package(url: "https://github.com/MainasuK/UITextView-Placeholder.git", from: "1.4.1"),
        .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.4.0"),
        .package(url: "https://github.com/Alamofire/AlamofireImage.git", from: "4.1.0"),
        .package(url: "https://github.com/apple/swift-collections.git", from: "1.0.3"),
        .package(url: "https://github.com/apple/swift-nio.git", from: "2.0.0"),
        .package(url: "https://github.com/Flipboard/FLAnimatedImage.git", from: "1.0.0"),
        .package(url: "https://github.com/kishikawakatsumi/KeychainAccess.git", from: "4.2.2"),
        .package(url: "https://github.com/mickpister/pirtch-MetaTextKit.git", branch: "main"),
        .package(url: "https://github.com/SDWebImage/SDWebImage.git", from: "5.12.0"),
        .package(url: "https://github.com/SDWebImage/SDWebImageSwiftUI.git", from: "3.1.4"),
        .package(url: "https://github.com/NextLevel/NextLevelSessionExporter.git", revision: "1fd5ad50fa415b4b197e9b05c0cdd3cc2ee6731e"),
        .package(url: "https://github.com/mickpister/pirtch-Bodega.git", branch: "main")
    ],
    targets: [
        // Targets are the basic building blocks of a package. A target can define a module or a test suite.
        // Targets can depend on other targets in this package, and on products in packages this package depends on.
        .target(
            name: "CoreDataStack",
            dependencies: [
                "PirtchCommon",
            ]
        ),
        .target(
            name: "PirtchAsset",
            dependencies: [],
            resources: [
                .process("Font"),
            ]
        ),
        .target(
            name: "PirtchCommon",
            dependencies: [
                "PirtchExtension",
            ]
        ),
        .target(
            name: "PirtchCore",
            dependencies: [
                "CoreDataStack",
                "PirtchAsset",
                "PirtchCommon",
                "PirtchLocalization",
                "PirtchSDK",
                .product(name: "Alamofire", package: "Alamofire"),
                .product(name: "AlamofireImage", package: "AlamofireImage"),
                .product(name: "KeychainAccess", package: "KeychainAccess"),
                .product(name: "MetaTextKit", package: "pirtch-MetaTextKit"),
                .product(name: "Bodega", package: "pirtch-Bodega")
            ]
        ),
        .target(
            name: "PirtchExtension",
            dependencies: []
        ),
        .target(
            name: "PirtchLocalization",
            dependencies: []
        ),
        .target(
            name: "PirtchSDK",
            dependencies: [
                .product(name: "NIOHTTP1", package: "swift-nio"),
                "PirtchCommon",
                "CoreDataStack",
                "PirtchLocalization"
            ]
        ),
        .target(
            name: "PirtchUI",
            dependencies: [
                "PirtchCore",
                .product(name: "FLAnimatedImage", package: "FLAnimatedImage"),
                .product(name: "UITextView+Placeholder", package: "UITextView-Placeholder"),
                .product(name: "OrderedCollections", package: "swift-collections"),
                .product(name: "MetaTextKit", package: "pirtch-MetaTextKit"),
                .product(name: "NextLevelSessionExporter", package: "NextLevelSessionExporter"),
                .product(name: "SDWebImage", package: "SDWebImage"),
                .product(name: "SDWebImageSwiftUI", package: "SDWebImageSwiftUI"),
            ]
        ),
        .testTarget(
            name: "PirtchSDKTests",
            dependencies: ["PirtchSDK"]
        ),
    ]
)
