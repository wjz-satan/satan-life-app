// swift-tools-version: 5.10
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SatanLifeApp",
    defaultLocalization: "zh_CN",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        // Products define the executables and libraries a package produces, and make them visible to other packages.
        .library(
            name: "SatanLifeApp",
            targets: ["SatanLifeApp"]),
    ],
    dependencies: [
        // 网络请求库
        .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.8.0"),
        // JSON解析库
        .package(url: "https://github.com/tristanhimmelman/ObjectMapper.git", from: "4.2.0"),
        // 图片加载库
        .package(url: "https://github.com/SDWebImage/SDWebImage.git", from: "5.18.0"),
        // 数据库
        .package(url: "https://github.com/stephencelis/SQLite.swift.git", from: "0.15.0"),
        // 图表库
        .package(url: "https://github.com/danielgindi/Charts.git", from: "4.1.0"),
        // 日历组件
        .package(url: "https://github.com/WenchaoD/FSCalendar.git", from: "2.8.1")
    ],
    targets: [
        // Targets are the basic building blocks of a package. A target can define a module or a test suite.
        // Targets can depend on other targets in this package, and on products in packages this package depends on.
        .target(
            name: "SatanLifeApp",
            dependencies: [
                "Alamofire",
                "ObjectMapper",
                "SDWebImage",
                "SQLite",
                "Charts",
                "FSCalendar"
            ],
            path: "Sources",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "SatanLifeAppTests",
            dependencies: ["SatanLifeApp"]),
    ]
)