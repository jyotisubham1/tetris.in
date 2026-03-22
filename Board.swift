//
//  Board.swift
//  tetris.in
//
//  Created by Jyotisubham Panda on 3/21/26.
//

import Foundation

/// Game board state
struct Board {
    // Dynamic sizing - will be set based on terminal size
    static var width = 10
    static var height = 20
    
    private var grid: [[TetrominoColor]]
    
    init() {
        grid = Array(
            repeating: Array(repeating: .empty, count: Board.width),
            count: Board.height
        )
    }
    
    init(width: Int, height: Int) {
        Board.width = width
        Board.height = height
        grid = Array(
            repeating: Array(repeating: .empty, count: width),
            count: height
        )
    }
    
    /// Check if a position is valid (within bounds and empty)
    func isValid(position: Position) -> Bool {
        guard position.row >= 0 && position.row < Board.height &&
              position.col >= 0 && position.col < Board.width else {
            return false
        }
        return grid[position.row][position.col] == .empty
    }
    
    /// Check if a tetromino can be placed at its current position
    func canPlace(_ tetromino: Tetromino) -> Bool {
        tetromino.filledPositions().allSatisfy { isValid(position: $0) }
    }
    
    /// Lock a tetromino into the board
    mutating func lock(_ tetromino: Tetromino) {
        for position in tetromino.filledPositions() {
            if position.row >= 0 && position.row < Board.height &&
               position.col >= 0 && position.col < Board.width {
                grid[position.row][position.col] = tetromino.type.color
            }
        }
    }
    
    /// Clear completed lines and return the number cleared
    mutating func clearLines() -> Int {
        var linesCleared = 0
        var newGrid: [[TetrominoColor]] = []
        
        for row in grid {
            if !row.allSatisfy({ $0 != .empty }) {
                newGrid.append(row)
            } else {
                linesCleared += 1
            }
        }
        
        // Add empty rows at the top
        while newGrid.count < Board.height {
            newGrid.insert(Array(repeating: .empty, count: Board.width), at: 0)
        }
        
        grid = newGrid
        return linesCleared
    }
    
    /// Get the color at a specific position
    func colorAt(row: Int, col: Int) -> TetrominoColor {
        guard row >= 0 && row < Board.height &&
              col >= 0 && col < Board.width else {
            return .empty
        }
        return grid[row][col]
    }
    
    /// Find the ghost position (where piece would land if dropped)
    func ghostPosition(for tetromino: Tetromino) -> Position {
        var ghost = tetromino
        while canPlace(ghost) {
            ghost.position = ghost.position.offset(row: 1)
        }
        return ghost.position.offset(row: -1)
    }
}
