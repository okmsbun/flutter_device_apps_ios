// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "flutter_device_apps_ios",
    platforms: [.iOS("13.0")],
    products: [
        .library(name: "flutter-device-apps-ios", targets: ["flutter_device_apps_ios"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "flutter_device_apps_ios",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ]
        )
    ]
)
