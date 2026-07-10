//
//  Package.swift
//  OPHSC
//
//  Created by Kenna Blackburn on 7/10/26.
//

// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "OPHSC",
    platforms: [.macOS(.v26)],
    products: [
        .executable(name: "hsc", targets: ["OPHSC"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/apple/swift-argument-parser.git/",
            .upToNextMajor(from: "1.8.2"),
        ),
    ],
    targets: [
        .target(
            name: "CWorkflowKit",
            linkerSettings: [
                .unsafeFlags([
                    "-F", "/System/Library/PrivateFrameworks",
                    "-framework", "WorkflowKit",
                ]),
            ],
        ),
        .executableTarget(
            name: "OPHSC",
            dependencies: [
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                "CWorkflowKit",
            ],
        ),
    ],
)
