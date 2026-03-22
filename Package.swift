// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "tetris",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "tetris",
            path: ".",
            exclude: [
                "PROJECT_FILES.md",
                "XCODE_SETUP_GUIDE.md",
                "README.md",
                "SETUP_CHECKLIST.md"
            ],
            sources: [
                "main.swift",
                "ANSI.swift",
                "Board.swift",
                "GameState.swift",
                "Renderer.swift",
                "TerminalController.swift",
                "Tetromino.swift"
            ]
        )
    ]
)
