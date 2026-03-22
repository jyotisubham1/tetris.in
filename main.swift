//
//  main.swift
//  tetris.in
//
//  Created by Jyotisubham Panda on 3/21/26.
//

import Foundation

// Main game function
func runGame() async {
    let terminal = TerminalController()
    var renderer = Renderer()
    
    // Initialize board dimensions based on terminal size
    renderer.initializeBoardSize()
    
    let game = GameState()
    
    // Setup terminal
    await terminal.enableRawMode()
    
    // Ensure cleanup on exit
    defer {
        Task {
            await terminal.disableRawMode()
            print("\n\nThanks for playing! 🎮\n")
        }
    }
    
    var lastDropTime = Date()
    var running = true
    
    // Initial render
    let initialData = await game.getRenderData()
    renderer.render(initialData)
    
    // Main game loop
    while running {
        // Handle input
        if let key = await terminal.readKey() {
            switch key {
            case "left":
                _ = await game.moveLeft()
            case "right":
                _ = await game.moveRight()
            case "down":
                _ = await game.moveDown()
            case "space":
                await game.hardDrop()
            case "up", "x":
                _ = await game.rotate()
            case "z":
                _ = await game.rotateCounterClockwise()
            case "c":
                await game.hold()
            case "p":
                await game.togglePause()
            case "q", "ctrl-c":
                running = false
                continue
            default:
                break
            }
        }
        
        // Auto-drop based on level
        let currentTime = Date()
        let dropInterval = await game.getDropInterval()
        
        if currentTime.timeIntervalSince(lastDropTime) >= dropInterval {
            await game.tick()
            lastDropTime = currentTime
        }
        
        // Render
        let data = await game.getRenderData()
        renderer.render(data)
        
        // Small sleep to prevent CPU spinning
        try? await Task.sleep(nanoseconds: 16_000_000) // ~60 FPS (16ms)
    }
    
    // Final render and cleanup
    await terminal.disableRawMode()
    print(ANSI.clearScreen)
    print(ANSI.moveTo(row: 1, col: 1))
    
    let finalData = await game.getRenderData()
    print("\n╔═══════════════════════════════════╗")
    print("║     Final Score: \(String(format: "%8d", finalData.score))      ║")
    print("║     Lines:       \(String(format: "%8d", finalData.lines))      ║")
    print("║     Level:       \(String(format: "%8d", finalData.level))      ║")
    print("╚═══════════════════════════════════╝\n")
}

// Main entry point

// Check if running in a proper terminal
func isProperTerminal() -> Bool {
    // Check if stdout is a TTY (terminal)
    guard isatty(STDOUT_FILENO) != 0 else {
        return false
    }
    
    // Check for TERM environment variable
    guard let term = ProcessInfo.processInfo.environment["TERM"],
          !term.isEmpty,
          term != "dumb" else {
        return false
    }
    
    return true
}

// Verify terminal support before running
if !isProperTerminal() {
    print("""
    ⚠️  WARNING: This game requires a proper terminal with ANSI support!
    
    Xcode's console doesn't fully support ANSI escape codes needed for this game.
    
    To play this game, please run it from Terminal:
    
    1. Open Terminal
    2. Navigate to this project directory
    3. Run: swift run
    
    Or build and run directly:
       swift build -c release
       .build/release/tetris
    
    """)
    exit(1)
}

Task {
    await runGame()
    exit(0)
}
dispatchMain()


