// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "pokétools",
  products: [
    .library(
      name: "PokéTools",
      targets: [
        "PokéTools",
      ],
    ),
    .executable(
      name: "poketools",
      targets: [
        "runner",
      ],
    )
  ],
  targets: [
    .target(
      name: "PokéTools",
      dependencies: [
      ],
    ),
    .executableTarget(
      name: "runner",
      dependencies: [
        "PokéTools",
      ],
    ),
  ],
)
