//
//  Renderer.swift
//  tetris.in
//
//  Created by Jyotisubham Panda on 3/21/26.
//

import Foundation

#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

/// Renders the game state to the terminal
struct Renderer {
    private var terminalSize: (width: Int, height: Int) {
        var size = winsize()
        guard ioctl(STDOUT_FILENO, UInt(TIOCGWINSZ), &size) == 0 else {
            return (120, 40) // Default fallback
        }
        return (Int(size.ws_col), Int(size.ws_row))
    }
    
    // Calculate optimal board dimensions based on terminal size
    private var optimalBoardHeight: Int {
        // Use most of vertical space (minus title, borders, footer)
        max(20, terminalSize.height - 6)
    }
    
    private var optimalBoardWidth: Int {
        // Calculate based on available horizontal space in 50% area
        let gameAreaWidth = Int(Double(terminalSize.width) * 0.50)
        let availableWidth = gameAreaWidth - 10 // Account for borders and padding
        let cellsWide = availableWidth / cellWidth
        return max(10, min(cellsWide, 15)) // Between 10-15 columns
    }
    
    // 50% for game, 25% for stats, 25% for controls
    private var gameAreaWidth: Int {
        Int(Double(terminalSize.width) * 0.50)
    }
    
    private var statsAreaWidth: Int {
        Int(Double(terminalSize.width) * 0.25)
    }
    
    private var controlsAreaWidth: Int {
        Int(Double(terminalSize.width) * 0.25)
    }
    
    private var cellWidth: Int { 
        // Calculate cell width to fill space nicely
        let gameAreaWidth = Int(Double(terminalSize.width) * 0.50)
        let boardWidth = 10 // Default columns
        let availablePerCell = (gameAreaWidth - 10) / boardWidth
        return max(4, min(availablePerCell, 8)) // Between 4-8 chars wide
    }
    
    private var boardStartRow: Int { 4 }
    
    private var boardStartCol: Int {
        // Center the board in the game area (50% of screen)
        let boardPixelWidth = (Board.width * cellWidth) + 2
        return max(2, (gameAreaWidth - boardPixelWidth) / 2)
    }
    
    private var statsCol: Int {
        gameAreaWidth + 2
    }
    
    private var controlsCol: Int {
        gameAreaWidth + statsAreaWidth + 4
    }
    
    // Initialize board dimensions on first use
    mutating func initializeBoardSize() {
        Board.width = optimalBoardWidth
        Board.height = optimalBoardHeight
    }
    
    func render(_ data: RenderData) {
        // Just move cursor to top - DON'T clear screen (causes flickering/multiple windows)
        print(ANSI.moveTo(row: 1, col: 1), terminator: "")
        
        // Title
        renderTitle()
        
        // Main game board (50% width)
        renderBoard(data)
        
        // Stats panel (25% width) - HOLD, NEXT, Score, Lines, Level
        renderStatsPanel(data)
        
        // Controls panel (25% width)
        renderControlsPanel()
        
        // Overlays (game over, paused)
        if data.state == .gameOver {
            renderGameOver(data)
        } else if data.state == .paused {
            renderPaused()
        }
        
        fflush(stdout)
    }
    
    private func renderTitle() {
        let width = terminalSize.width
        let titleText = "🎮  T E T R I S  -  Terminal Edition  🎮"
        let padding = max(0, (width - titleText.count - 4) / 2)
        let border = String(repeating: "═", count: width - 2)
        
        print(ANSI.moveTo(row: 1, col: 1), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(100, 200, 255))╔\(border)╗\(ANSI.reset)")
        
        print(ANSI.moveTo(row: 2, col: 1), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(100, 200, 255))║\(ANSI.reset)", terminator: "")
        print(String(repeating: " ", count: padding), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(100, 200, 255))\(titleText)\(ANSI.reset)", terminator: "")
        print(String(repeating: " ", count: width - padding - titleText.count - 2), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(100, 200, 255))║\(ANSI.reset)")
        
        print(ANSI.moveTo(row: 3, col: 1), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(100, 200, 255))╚\(border)╝\(ANSI.reset)")
    }
    
    private func renderBoard(_ data: RenderData) {
        let row = boardStartRow
        let col = boardStartCol
        let cellW = cellWidth
        let boardPixelWidth = Board.width * cellW
        
        // Top border
        print(ANSI.moveTo(row: row, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(150, 150, 150))╔\(String(repeating: "═", count: boardPixelWidth))╗\(ANSI.reset)")
        
        // Render each row
        for boardRow in 0..<Board.height {
            print(ANSI.moveTo(row: row + 1 + boardRow, col: col), terminator: "")
            print("\(ANSI.bold)\(ANSI.fgRGB(150, 150, 150))║\(ANSI.reset)", terminator: "")
            
            for boardCol in 0..<Board.width {
                let position = Position(row: boardRow, col: boardCol)
                let color = getCellColor(at: position, data: data)
                
                // Use dynamic block width
                print("\(color.bg)\(color.blockWithWidth(cellWidth))\(ANSI.reset)", terminator: "")
            }
            
            print("\(ANSI.bold)\(ANSI.fgRGB(150, 150, 150))║\(ANSI.reset)")
        }
        
        // Bottom border
        print(ANSI.moveTo(row: row + Board.height + 1, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(150, 150, 150))╚\(String(repeating: "═", count: boardPixelWidth))╝\(ANSI.reset)")
    }
    
    private func getCellColor(at position: Position, data: RenderData) -> TetrominoColor {
        // IMPORTANT: Check current piece FIRST (it should render on top of ghost)
        if let piece = data.currentPiece {
            if piece.filledPositions().contains(position) {
                return piece.type.color
            }
        }
        
        // Check board color next (locked pieces)
        let boardColor = data.board.colorAt(row: position.row, col: position.col)
        if boardColor != .empty {
            return boardColor
        }
        
        // Only show ghost piece if cell is empty and not occupied by current piece
        if let ghost = data.ghostPiece {
            if ghost.filledPositions().contains(position) {
                // Only show ghost if it's below the current piece
                if let current = data.currentPiece,
                   ghost.position.row > current.position.row {
                    return .ghost
                }
            }
        }
        
        // Empty cell
        return .empty
    }
    
    
    private func renderStatBox(title: String, value: String, row: Int, col: Int, width: Int, color: (Int, Int, Int)) {
        let border = String(repeating: "═", count: max(2, width - 2))
        let padding = max(0, (width - title.count - 2) / 2)
        let titleLine = String(repeating: " ", count: padding) + title + String(repeating: " ", count: max(0, width - padding - title.count - 2))
        
        let valuePadding = max(0, (width - value.count - 2) / 2)
        let valueLine = String(repeating: " ", count: valuePadding) + value + String(repeating: " ", count: max(0, width - valuePadding - value.count - 2))
        
        print(ANSI.moveTo(row: row, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(color.0, color.1, color.2))╔\(border)╗\(ANSI.reset)")
        
        print(ANSI.moveTo(row: row + 1, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(color.0, color.1, color.2))║\(titleLine)║\(ANSI.reset)")
        
        print(ANSI.moveTo(row: row + 2, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(color.0, color.1, color.2))║\(valueLine)║\(ANSI.reset)")
        
        print(ANSI.moveTo(row: row + 3, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(color.0, color.1, color.2))╚\(border)╝\(ANSI.reset)")
    }
    
    private func renderStatsPanel(_ data: RenderData) {
        let col = statsCol
        let width = statsAreaWidth - 4
        var row = boardStartRow
        
        // Score
        renderStatBox(
            title: "SCORE",
            value: String(data.score),
            row: row,
            col: col,
            width: width,
            color: (255, 215, 0)
        )
        row += 5
        
        // Lines
        renderStatBox(
            title: "LINES",
            value: String(data.lines),
            row: row,
            col: col,
            width: width,
            color: (100, 255, 100)
        )
        row += 5
        
        // Level
        renderStatBox(
            title: "LEVEL",
            value: String(data.level),
            row: row,
            col: col,
            width: width,
            color: (255, 100, 255)
        )
        row += 6
        
        // Hold piece
        renderHoldPiece(data.heldPiece, row: row, col: col, width: width)
        row += 10
        
        // Next pieces
        renderNextPieces(data.nextPieces, row: row, col: col, width: width)
    }
    
    private func renderControlsPanel() {
        let col = controlsCol
        var row = boardStartRow
        
        let controls = [
            ("🎮 CONTROLS", (100, 200, 255), true),
            ("", (0, 0, 0), false),
            ("← →  Move Left/Right", (200, 200, 200), false),
            ("↓    Soft Drop", (200, 200, 200), false),
            ("SPC  Hard Drop", (200, 200, 200), false),
            ("", (0, 0, 0), false),
            ("Z    Rotate CCW ↺", (200, 200, 200), false),
            ("X    Rotate CW ↻", (200, 200, 200), false),
            ("C    Hold Piece", (200, 200, 200), false),
            ("", (0, 0, 0), false),
            ("P    Pause", (200, 200, 200), false),
            ("Q    Quit", (200, 200, 200), false),
            ("", (0, 0, 0), false),
            ("", (0, 0, 0), false),
            ("💡 TIPS", (100, 200, 255), true),
            ("", (0, 0, 0), false),
            ("• Clear 4 lines at", (180, 180, 180), false),
            ("  once for TETRIS!", (180, 180, 180), false),
            ("", (0, 0, 0), false),
            ("• More lines cleared", (180, 180, 180), false),
            ("  = higher level", (180, 180, 180), false),
            ("  = faster speed!", (180, 180, 180), false),
            ("", (0, 0, 0), false),
            ("• Use HOLD (C) to", (180, 180, 180), false),
            ("  save pieces for", (180, 180, 180), false),
            ("  the perfect moment", (180, 180, 180), false),
        ]
        
        for (text, color, isBold) in controls {
            guard row < terminalSize.height - 2 else { break }
            
            print(ANSI.moveTo(row: row, col: col), terminator: "")
            if text.isEmpty {
                print("")
            } else if isBold {
                print("\(ANSI.bold)\(ANSI.fgRGB(color.0, color.1, color.2))\(text)\(ANSI.reset)")
            } else {
                print("\(ANSI.fgRGB(color.0, color.1, color.2))\(text)\(ANSI.reset)")
            }
            row += 1
        }
    }
    
    private func renderHoldPiece(_ piece: TetrominoType?, row: Int, col: Int, width: Int) {
        let border = String(repeating: "═", count: max(2, width - 2))
        let padding = max(0, (width - 6) / 2) // "HOLD" is 4 chars
        let titleLine = String(repeating: " ", count: padding) + "HOLD" + String(repeating: " ", count: max(0, width - padding - 6))
        
        print(ANSI.moveTo(row: row, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(200, 200, 200))╔\(border)╗\(ANSI.reset)")
        
        print(ANSI.moveTo(row: row + 1, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(200, 200, 200))║\(titleLine)║\(ANSI.reset)")
        
        if let piece = piece {
            renderMiniPiece(piece, row: row + 3, col: col + 2, compact: true)
        } else {
            for i in 2...6 {
                print(ANSI.moveTo(row: row + i, col: col), terminator: "")
                let emptyLine = String(repeating: " ", count: max(0, width - 2))
                print("\(ANSI.bold)\(ANSI.fgRGB(200, 200, 200))║\(emptyLine)║\(ANSI.reset)")
            }
        }
        
        print(ANSI.moveTo(row: row + 7, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(200, 200, 200))╚\(border)╝\(ANSI.reset)")
    }
    
    private func renderNextPieces(_ pieces: [TetrominoType], row: Int, col: Int, width: Int) {
        var currentRow = row
        let border = String(repeating: "═", count: max(2, width - 2))
        let padding = max(0, (width - 6) / 2) // "NEXT" is 4 chars
        let titleLine = String(repeating: " ", count: padding) + "NEXT" + String(repeating: " ", count: max(0, width - padding - 6))
        
        print(ANSI.moveTo(row: currentRow, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(200, 200, 200))╔\(border)╗\(ANSI.reset)")
        currentRow += 1
        
        print(ANSI.moveTo(row: currentRow, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(200, 200, 200))║\(titleLine)║\(ANSI.reset)")
        currentRow += 1
        
        let maxPieces = min(3, pieces.count) // Show up to 3 next pieces
        for (index, piece) in pieces.prefix(maxPieces).enumerated() {
            if index > 0 {
                currentRow += 1
            }
            renderMiniPiece(piece, row: currentRow, col: col + 3, compact: true)
            currentRow += 5
        }
        
        // Add padding rows if needed
        for _ in 0..<2 {
            print(ANSI.moveTo(row: currentRow, col: col), terminator: "")
            let emptyLine = String(repeating: " ", count: max(0, width - 2))
            print("\(ANSI.bold)\(ANSI.fgRGB(200, 200, 200))║\(emptyLine)║\(ANSI.reset)")
            currentRow += 1
        }
        
        print(ANSI.moveTo(row: currentRow, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(200, 200, 200))╚\(border)╝\(ANSI.reset)")
    }
    
    private func renderMiniPiece(_ type: TetrominoType, row: Int, col: Int, compact: Bool) {
        let shape = type.shape
        let color = type.color
        
        for (rowIndex, shapeRow) in shape.enumerated() {
            print(ANSI.moveTo(row: row + rowIndex, col: col), terminator: "")
            for cell in shapeRow {
                if cell {
                    print("\(color.bg)\(color.miniBlock)\(ANSI.reset)", terminator: "")
                } else {
                    print("  ", terminator: "")
                }
            }
        }
    }
    
    private func renderControls() {
        // Footer
        let row = terminalSize.height - 1
        let col = 2
        
        print(ANSI.moveTo(row: row, col: col), terminator: "")
        print("\(ANSI.dim)Terminal: \(terminalSize.width)×\(terminalSize.height)\(ANSI.reset)")
    }
    
    private func renderGameOver(_ data: RenderData) {
        let row = boardStartRow + 8
        let col = boardStartCol + 3
        
        print(ANSI.moveTo(row: row, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(255, 50, 50))╔══════════════╗\(ANSI.reset)")
        print(ANSI.moveTo(row: row + 1, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(255, 50, 50))║  GAME OVER!  ║\(ANSI.reset)")
        print(ANSI.moveTo(row: row + 2, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(255, 50, 50))║              ║\(ANSI.reset)")
        print(ANSI.moveTo(row: row + 3, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(255, 50, 50))║ Score: \(String(format: "%5d", data.score)) ║\(ANSI.reset)")
        print(ANSI.moveTo(row: row + 4, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(255, 50, 50))║              ║\(ANSI.reset)")
        print(ANSI.moveTo(row: row + 5, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(255, 50, 50))║  Press Q     ║\(ANSI.reset)")
        print(ANSI.moveTo(row: row + 6, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(255, 50, 50))╚══════════════╝\(ANSI.reset)")
    }
    
    private func renderPaused() {
        let row = boardStartRow + 9
        let col = boardStartCol + 4
        
        print(ANSI.moveTo(row: row, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(255, 255, 100))╔════════════╗\(ANSI.reset)")
        print(ANSI.moveTo(row: row + 1, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(255, 255, 100))║   PAUSED   ║\(ANSI.reset)")
        print(ANSI.moveTo(row: row + 2, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(255, 255, 100))║  Press P   ║\(ANSI.reset)")
        print(ANSI.moveTo(row: row + 3, col: col), terminator: "")
        print("\(ANSI.bold)\(ANSI.fgRGB(255, 255, 100))╚════════════╝\(ANSI.reset)")
    }
}
