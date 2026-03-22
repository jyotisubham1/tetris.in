//
//  ANSI.swift
//  tetris.in
//
//  Created by Jyotisubham Panda on 3/21/26.
//

import Foundation

/// ANSI escape code utilities for terminal control
enum ANSI {
    // Cursor control
    static func moveTo(row: Int, col: Int) -> String {
        "\u{001B}[\(row);\(col)H"
    }
    
    static let hideCursor = "\u{001B}[?25l"
    static let showCursor = "\u{001B}[?25h"
    static let clearScreen = "\u{001B}[2J"
    static let clearLine = "\u{001B}[K"
    
    // Alternate screen buffer (prevents scrolling, creates isolated screen)
    static let enterAltScreen = "\u{001B}[?1049h"
    static let exitAltScreen = "\u{001B}[?1049l"
    
    // Styling
    static let reset = "\u{001B}[0m"
    static let bold = "\u{001B}[1m"
    static let dim = "\u{001B}[2m"
    
    // 256-color support
    static func fg256(_ color: Int) -> String {
        "\u{001B}[38;5;\(color)m"
    }
    
    static func bg256(_ color: Int) -> String {
        "\u{001B}[48;5;\(color)m"
    }
    
    // RGB color support (for modern terminals)
    static func fgRGB(_ r: Int, _ g: Int, _ b: Int) -> String {
        "\u{001B}[38;2;\(r);\(g);\(b)m"
    }
    
    static func bgRGB(_ r: Int, _ g: Int, _ b: Int) -> String {
        "\u{001B}[48;2;\(r);\(g);\(b)m"
    }
}

/// Color scheme for tetrominoes
enum TetrominoColor: CaseIterable {
    case cyan    // I piece
    case yellow  // O piece
    case purple  // T piece
    case green   // S piece
    case red     // Z piece
    case blue    // J piece
    case orange  // L piece
    case ghost   // Ghost piece
    case empty
    
    var fg: String {
        switch self {
        case .cyan:    return ANSI.fgRGB(0, 255, 255)
        case .yellow:  return ANSI.fgRGB(255, 255, 0)
        case .purple:  return ANSI.fgRGB(160, 32, 240)
        case .green:   return ANSI.fgRGB(0, 255, 0)
        case .red:     return ANSI.fgRGB(255, 0, 0)
        case .blue:    return ANSI.fgRGB(0, 112, 255)
        case .orange:  return ANSI.fgRGB(255, 165, 0)
        case .ghost:   return ANSI.fgRGB(100, 100, 100)
        case .empty:   return ANSI.reset
        }
    }
    
    var bg: String {
        switch self {
        case .cyan:    return ANSI.bgRGB(0, 200, 200)
        case .yellow:  return ANSI.bgRGB(200, 200, 0)
        case .purple:  return ANSI.bgRGB(128, 0, 192)
        case .green:   return ANSI.bgRGB(0, 200, 0)
        case .red:     return ANSI.bgRGB(200, 0, 0)
        case .blue:    return ANSI.bgRGB(0, 90, 200)
        case .orange:  return ANSI.bgRGB(200, 132, 0)
        case .ghost:   return ANSI.reset
        case .empty:   return ANSI.reset
        }
    }
    
    var block: String {
        // Dynamic block size based on Renderer's cell width
        let width = 8 // Default to 8
        let pattern = String(repeating: "█", count: width)
        let ghostPattern = String(repeating: "░", count: width)
        let emptyPattern = String(repeating: " ", count: width)
        
        switch self {
        case .ghost:   return ghostPattern
        case .empty:   return emptyPattern
        default:       return pattern
        }
    }
    
    func blockWithWidth(_ width: Int) -> String {
        let pattern = String(repeating: "█", count: width)
        let ghostPattern = String(repeating: "░", count: width)
        let emptyPattern = String(repeating: " ", count: width)
        
        switch self {
        case .ghost:   return ghostPattern
        case .empty:   return emptyPattern
        default:       return pattern
        }
    }
}

extension TetrominoColor {
    // Mini piece blocks (for hold/next displays) - always 2 chars
    var miniBlock: String {
        switch self {
        case .ghost:   return "░░"
        case .empty:   return "  "
        default:       return "██"
        }
    }
}
