//
//  GameState.swift
//  tetris.in
//
//  Created by Jyotisubham Panda on 3/21/26.
//

import Foundation

/// Main game state and logic
actor GameState {
    enum State {
        case playing
        case paused
        case gameOver
    }
    
    private var board: Board
    private var currentPiece: Tetromino?
    private var heldPiece: TetrominoType?
    private var canSwapHold: Bool = true
    private var nextPieces: [TetrominoType] = []
    
    private(set) var state: State = .playing
    private(set) var score: Int = 0
    private(set) var lines: Int = 0
    private(set) var level: Int = 1
    
    init() {
        self.board = Board()
        // Initialize with two bags of pieces for smoother gameplay
        var bag = TetrominoType.allCases.shuffled()
        bag.append(contentsOf: TetrominoType.allCases.shuffled())
        self.nextPieces = bag
        
        // Spawn the first piece
        let type = nextPieces.removeFirst()
        let piece = Tetromino(type: type)
        self.currentPiece = piece
        self.canSwapHold = true
        // Note: We can't check if placement is valid in init since board.canPlace 
        // requires the piece, but the game will handle this on first tick
    }
    
    // MARK: - Piece Generation
    
    private func generateNextPieces() -> [TetrominoType] {
        // Use "bag" randomization for fair piece distribution
        var bag = TetrominoType.allCases.shuffled()
        bag.append(contentsOf: TetrominoType.allCases.shuffled())
        return bag
    }
    
    private func spawnNewPiece() {
        if nextPieces.count < 7 {
            nextPieces.append(contentsOf: TetrominoType.allCases.shuffled())
        }
        
        let type = nextPieces.removeFirst()
        let piece = Tetromino(type: type)
        
        if board.canPlace(piece) {
            currentPiece = piece
            canSwapHold = true
        } else {
            state = .gameOver
        }
    }
    
    // MARK: - Game Actions
    
    func moveLeft() -> Bool {
        guard state == .playing, var piece = currentPiece else { return false }
        piece.position = piece.position.offset(col: -1)
        if board.canPlace(piece) {
            currentPiece = piece
            return true
        }
        return false
    }
    
    func moveRight() -> Bool {
        guard state == .playing, var piece = currentPiece else { return false }
        piece.position = piece.position.offset(col: 1)
        if board.canPlace(piece) {
            currentPiece = piece
            return true
        }
        return false
    }
    
    func moveDown() -> Bool {
        guard state == .playing, var piece = currentPiece else { return false }
        piece.position = piece.position.offset(row: 1)
        if board.canPlace(piece) {
            currentPiece = piece
            return true
        }
        return false
    }
    
    func hardDrop() {
        guard state == .playing, let piece = currentPiece else { return }
        let ghostPos = board.ghostPosition(for: piece)
        var droppedPiece = piece
        droppedPiece.position = ghostPos
        currentPiece = droppedPiece
        lockPiece()
    }
    
    func rotate() -> Bool {
        guard state == .playing, let piece = currentPiece else { return false }
        let rotated = piece.rotated()
        
        // Try basic rotation
        if board.canPlace(rotated) {
            currentPiece = rotated
            return true
        }
        
        // Try wall kicks
        let kicks = [(0, -1), (0, 1), (0, -2), (0, 2), (-1, 0)]
        for (rowOffset, colOffset) in kicks {
            var kicked = rotated
            kicked.position = kicked.position.offset(row: rowOffset, col: colOffset)
            if board.canPlace(kicked) {
                currentPiece = kicked
                return true
            }
        }
        
        return false
    }
    
    func rotateCounterClockwise() -> Bool {
        guard state == .playing, let piece = currentPiece else { return false }
        let rotated = piece.rotatedCounterClockwise()
        
        if board.canPlace(rotated) {
            currentPiece = rotated
            return true
        }
        
        // Try wall kicks
        let kicks = [(0, -1), (0, 1), (0, -2), (0, 2), (-1, 0)]
        for (rowOffset, colOffset) in kicks {
            var kicked = rotated
            kicked.position = kicked.position.offset(row: rowOffset, col: colOffset)
            if board.canPlace(kicked) {
                currentPiece = kicked
                return true
            }
        }
        
        return false
    }
    
    func hold() {
        guard state == .playing, canSwapHold, let piece = currentPiece else { return }
        
        if let held = heldPiece {
            // Swap current with held
            currentPiece = Tetromino(type: held)
            heldPiece = piece.type
        } else {
            // Store current and spawn new
            heldPiece = piece.type
            spawnNewPiece()
        }
        
        canSwapHold = false
    }
    
    func togglePause() {
        switch state {
        case .playing:
            state = .paused
        case .paused:
            state = .playing
        case .gameOver:
            break
        }
    }
    
    func tick() {
        guard state == .playing else { return }
        
        if !moveDown() {
            lockPiece()
        }
    }
    
    private func lockPiece() {
        guard let piece = currentPiece else { return }
        
        board.lock(piece)
        let linesCleared = board.clearLines()
        
        if linesCleared > 0 {
            lines += linesCleared
            
            // Scoring based on lines cleared (Tetris scoring)
            let points: Int
            switch linesCleared {
            case 1: points = 100 * level
            case 2: points = 300 * level
            case 3: points = 500 * level
            case 4: points = 800 * level // Tetris!
            default: points = 0
            }
            score += points
            
            // Level up every 10 lines
            level = (lines / 10) + 1
        }
        
        spawnNewPiece()
    }
    
    // MARK: - Rendering Data
    
    func getRenderData() -> RenderData {
        var ghostPiece: Tetromino?
        if let piece = currentPiece {
            var ghost = piece
            ghost.position = board.ghostPosition(for: piece)
            ghostPiece = ghost
        }
        
        return RenderData(
            board: board,
            currentPiece: currentPiece,
            ghostPiece: ghostPiece,
            heldPiece: heldPiece,
            nextPieces: Array(nextPieces.prefix(3)),
            score: score,
            lines: lines,
            level: level,
            state: state
        )
    }
    
    func getDropInterval() -> TimeInterval {
        // Speed increases with level
        let baseInterval = 1.0
        let speedMultiplier = pow(0.85, Double(level - 1))
        return max(0.1, baseInterval * speedMultiplier)
    }
}

/// Snapshot of game state for rendering
struct RenderData {
    let board: Board
    let currentPiece: Tetromino?
    let ghostPiece: Tetromino?
    let heldPiece: TetrominoType?
    let nextPieces: [TetrominoType]
    let score: Int
    let lines: Int
    let level: Int
    let state: GameState.State
}
