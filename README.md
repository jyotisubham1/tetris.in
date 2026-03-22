# 🎮 Terminal Tetris

A modern, lightweight, and visually stunning Tetris implementation for macOS terminals. Built with Swift 6 using modern concurrency features.

## ✨ Features

- 🎨 **Beautiful RGB Colors** - Vibrant, true-color pieces using ANSI escape sequences
- 👻 **Ghost Piece** - See where your piece will land
- 🔄 **Hold Piece** - Store a piece for later use
- 📊 **Next Piece Preview** - See the next 3 pieces coming
- 🏆 **Progressive Difficulty** - Speed increases with level
- 🎯 **Classic Scoring** - Traditional Tetris scoring system
- ⚡ **Lightweight** - Pure terminal, no GUI overhead
- 🖥️ **Works Everywhere** - Terminal.app, iTerm2, or any ANSI-compatible terminal

## 🎮 Controls

| Key | Action |
|-----|--------|
| `←` `→` | Move piece left/right |
| `↓` | Soft drop (move down faster) |
| `SPACE` | Hard drop (instant drop) |
| `Z` | Rotate counter-clockwise |
| `X` or `↑` | Rotate clockwise |
| `C` | Hold current piece |
| `P` | Pause/Resume game |
| `Q` | Quit game |

## 🚀 How to Build & Run

### In Xcode

1. **Open the project** in Xcode
2. **Select "My Mac"** as the run destination
3. **Press `Cmd+R`** to build and run
4. The game will launch in the Xcode console

### From Terminal

If you want to run it in an actual terminal (for best experience):

1. **Build the project** in Xcode (`Cmd+B`)
2. **Find the executable** (usually in `DerivedData`)
3. **Run it from Terminal**:

```bash
# Navigate to your build products
cd ~/Library/Developer/Xcode/DerivedData/tetris.in-*/Build/Products/Debug/

# Run the game
./tetris.in
```

### Better Method: Create a Run Script

Add a new scheme or run this from Terminal:

```bash
# Build
xcodebuild -scheme tetris.in -configuration Release

# Run
./build/Release/tetris.in
```

## 📊 Scoring

- **1 Line**: 100 × Level
- **2 Lines**: 300 × Level
- **3 Lines**: 500 × Level
- **4 Lines (Tetris!)**: 800 × Level

Level increases every 10 lines cleared, which also increases the fall speed!

## 🎯 Gameplay Tips

1. **Use the Ghost Piece** - The translucent piece shows where your current piece will land
2. **Hold Strategy** - Save I-pieces for clearing 4 lines at once (Tetris!)
3. **Plan Ahead** - Use the next piece preview to strategize
4. **Speed Matters** - The game gets faster every 10 lines cleared
5. **Wall Kicks** - The game supports wall kicks for rotation near edges

## 🛠️ Technical Details

### Architecture

- **Swift 6** with modern concurrency (async/await, actors)
- **Actor-based Game State** for thread-safe state management
- **ANSI Escape Codes** for terminal rendering
- **Raw Terminal Mode** for real-time key input
- **Bag Randomization** for fair piece distribution

### Files

- `main.swift` - Game loop and entry point
- `ANSI.swift` - Terminal control and colors
- `TerminalController.swift` - Raw input handling
- `Tetromino.swift` - Piece definitions and rotation
- `Board.swift` - Game board logic
- `GameState.swift` - State management (Actor)
- `Renderer.swift` - Terminal rendering

## 🐛 Troubleshooting

**Colors don't display correctly?**
- Make sure your terminal supports 24-bit color
- Try iTerm2 for the best experience
- When running from Xcode console, colors might be limited

**Keys not responding?**
- Make sure you're running in an actual terminal, not Xcode's console
- Build and run the executable from Terminal.app or iTerm2

**Game is too fast/slow?**
- Edit the `getDropInterval()` function in `GameState.swift`
- Adjust the `baseInterval` value (default is 1.0 second)

## 📝 Project Structure

```
tetris.in/
├── main.swift              # Entry point
├── ANSI.swift              # Terminal colors
├── TerminalController.swift # Input handling
├── Tetromino.swift         # Piece logic
├── Board.swift             # Game board
├── GameState.swift         # Game state (Actor)
└── Renderer.swift          # Rendering
```

## 🎓 What You Can Learn

This project demonstrates:
- Terminal programming with ANSI codes
- Real-time input handling in Swift
- Game loop architecture
- State management with actors
- Swift 6 concurrency patterns
- Clean code architecture

---

**Enjoy the game! 🎮✨**

Made with ❤️ and Swift • March 2026
