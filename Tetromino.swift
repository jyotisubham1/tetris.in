//
//  Tetromino.swift
//  tetris.in
//
//  Created by Jyotisubham Panda on 3/21/26.
//

import Foundation

/// Position in the game grid
struct Position: Equatable {
    var row: Int
    var col: Int
    
    func offset(row: Int = 0, col: Int = 0) -> Position {
        Position(row: self.row + row, col: self.col + col)
    }
}

/// Tetromino types
enum TetrominoType: CaseIterable {
    case I, O, T, S, Z, J, L
    
    var color: TetrominoColor {
        switch self {
        case .I: return .cyan
        case .O: return .yellow
        case .T: return .purple
        case .S: return .green
        case .Z: return .red
        case .J: return .blue
        case .L: return .orange
        }
    }
    
    /// Initial shape definition (4x4 grid)
    var shape: [[Bool]] {
        switch self {
        case .I:
            return [
                [false, false, false, false],
                [true,  true,  true,  true],
                [false, false, false, false],
                [false, false, false, false]
            ]
        case .O:
            return [
                [false, false, false, false],
                [false, true,  true,  false],
                [false, true,  true,  false],
                [false, false, false, false]
            ]
        case .T:
            return [
                [false, false, false, false],
                [false, true,  false, false],
                [true,  true,  true,  false],
                [false, false, false, false]
            ]
        case .S:
            return [
                [false, false, false, false],
                [false, true,  true,  false],
                [true,  true,  false, false],
                [false, false, false, false]
            ]
        case .Z:
            return [
                [false, false, false, false],
                [true,  true,  false, false],
                [false, true,  true,  false],
                [false, false, false, false]
            ]
        case .J:
            return [
                [false, false, false, false],
                [true,  false, false, false],
                [true,  true,  true,  false],
                [false, false, false, false]
            ]
        case .L:
            return [
                [false, false, false, false],
                [false, false, true,  false],
                [true,  true,  true,  false],
                [false, false, false, false]
            ]
        }
    }
}

/// Active tetromino piece
struct Tetromino {
    let type: TetrominoType
    var position: Position
    var shape: [[Bool]]
    
    init(type: TetrominoType, startCol: Int = 3) {
        self.type = type
        self.position = Position(row: 0, col: startCol)
        self.shape = type.shape
    }
    
    /// Get all filled positions of this tetromino
    func filledPositions() -> [Position] {
        var positions: [Position] = []
        for (rowIndex, row) in shape.enumerated() {
            for (colIndex, filled) in row.enumerated() {
                if filled {
                    positions.append(Position(
                        row: position.row + rowIndex,
                        col: position.col + colIndex
                    ))
                }
            }
        }
        return positions
    }
    
    /// Rotate the piece clockwise
    func rotated() -> Tetromino {
        var rotated = self
        let n = shape.count
        var newShape = Array(repeating: Array(repeating: false, count: n), count: n)
        
        for row in 0..<n {
            for col in 0..<n {
                newShape[col][n - 1 - row] = shape[row][col]
            }
        }
        
        rotated.shape = newShape
        return rotated
    }
    
    /// Rotate the piece counter-clockwise
    func rotatedCounterClockwise() -> Tetromino {
        var rotated = self
        let n = shape.count
        var newShape = Array(repeating: Array(repeating: false, count: n), count: n)
        
        for row in 0..<n {
            for col in 0..<n {
                newShape[n - 1 - col][row] = shape[row][col]
            }
        }
        
        rotated.shape = newShape
        return rotated
    }
}
