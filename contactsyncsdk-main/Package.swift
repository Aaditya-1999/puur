// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "ContactsSyncing",
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(name: "ContactsSyncing", targets: ["ContactsSyncing"]),
        
    ],
    dependencies: [
        // Dependencies declare other packages that this package depends on.
        .package(url: "https://github.com/realm/realm-swift.git", from: "10.47.0"),
        .package(url: "https://github.com/SwiftyJSON/SwiftyJSON.git", from: "4.0.0"),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target( name: "ContactsSyncing", dependencies: [.product(name: "RealmSwift", package: "realm-swift"),
            .product(name: "SwiftyJSON", package: "SwiftyJSON")]),
            .testTarget( name: "ContactsSyncingTests", dependencies: ["ContactsSyncing"]),
    ]
)
