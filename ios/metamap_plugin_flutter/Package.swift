// swift-tools-version: 5.9
// Swift Package Manager manifest for the MetaMap Flutter plugin.
//
// This lives alongside `ios/metamap_plugin_flutter.podspec` so the plugin can
// be consumed through either Swift Package Manager or CocoaPods. Both build
// the same sources from `Sources/metamap_plugin_flutter/`.
//
// `Flutter` itself is not declared as a dependency: the Flutter tool injects
// the Flutter framework when it builds the plugin package.
//
// The iOS deployment target is kept in sync with MetaMapSDK's own Package.swift
// (15.6) and with `s.platform` in the podspec.

import PackageDescription

let package = Package(
    name: "metamap_plugin_flutter",
    platforms: [
        .iOS("15.6")
    ],
    products: [
        .library(
            name: "metamap-plugin-flutter",
            targets: ["metamap_plugin_flutter"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/GetMetaMap/metamap-ios-sdk.git",
            from: "3.23.34"
        )
    ],
    targets: [
        .target(
            name: "metamap_plugin_flutter",
            dependencies: [
                .product(name: "MetaMapSDK", package: "metamap-ios-sdk")
            ]
        )
    ]
)
