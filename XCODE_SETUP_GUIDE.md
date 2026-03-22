# 🚨 XCODE SETUP GUIDE - Add These Files!

## The Problem

Your Xcode project only has `main.swift` right now. You need to add 6 more Swift files!

## Solution: Add Files to Xcode

### Method 1: Add Files from Finder (EASIEST!)

1. Open **Finder**
2. Navigate to: `/Users/jyotisubham/Documents/Projects/repo/tetris.in`
3. You should see these files already created:
   - ANSI.swift
   - TerminalController.swift
   - Tetromino.swift
   - Board.swift
   - GameState.swift
   - Renderer.swift

4. **Select all 6 files** in Finder
5. **Drag them into your Xcode project** (in the Project Navigator)
6. In the dialog that appears:
   - ✅ Check "Copy items if needed"
   - ✅ Check "Create groups"
   - ✅ Check your target (tetris.in)
   - Click "Finish"

### Method 2: Create New Files in Xcode

If the files don't appear in Finder, create them manually in Xcode:

For EACH file below:
1. In Xcode: `File → New → File...` (or `Cmd+N`)
2. Choose **"Swift File"**
3. Name it exactly as shown
4. Copy the entire content from this guide

---

## 📄 File 1: ANSI.swift

```swift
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
        switch self {
        case .ghost:   return "░░"
        case .empty:   return "  "
        default:       return "██"
        }
    }
}
```

---

## ✅ Quick Check

After adding all files, your Project Navigator should show:

```
tetris.in
├── main.swift ✅
├── ANSI.swift ✅
├── TerminalController.swift ✅
├── Tetromino.swift ✅
├── Board.swift ✅
├── GameState.swift ✅
└── Renderer.swift ✅
```

---

## 🎯 Next Steps

1. **Add all 6 files** to your Xcode project
2. **Build** (`Cmd+B`) - should compile without errors
3. **Run** (`Cmd+R`) - game should launch!

---

The other 5 files are too long for this guide. Check these files in `/repo/`:
- TerminalController.swift
- Tetromino.swift
- Board.swift
- GameState.swift
- Renderer.swift

You can view them by asking me: "Show me Board.swift" or "Display GameState.swift"
