//
//  TerminalController.swift
//  tetris.in
//
//  Created by Jyotisubham Panda on 3/21/26.
//

import Foundation

/// Terminal control for raw input mode
actor TerminalController {
    private var originalTermios: termios?
    
    func enableRawMode() {
        var raw = termios()
        tcgetattr(STDIN_FILENO, &raw)
        originalTermios = raw
        
        // Disable canonical mode and echo
        raw.c_lflag &= ~(UInt(ICANON | ECHO))
        
        // Set read timeout to 0.1 seconds for non-blocking input
        raw.c_cc.16 = 0  // VMIN
        raw.c_cc.17 = 1  // VTIME (in deciseconds)
        
        tcsetattr(STDIN_FILENO, TCSAFLUSH, &raw)
        
        // Enter alternate screen buffer (prevents scrolling, isolated screen)
        print(ANSI.enterAltScreen, terminator: "")
        
        // Hide cursor and clear screen
        print(ANSI.hideCursor, terminator: "")
        print(ANSI.clearScreen, terminator: "")
        print(ANSI.moveTo(row: 1, col: 1), terminator: "")
        fflush(stdout)
    }
    
    func disableRawMode() {
        guard var original = originalTermios else { return }
        tcsetattr(STDIN_FILENO, TCSAFLUSH, &original)
        
        // Show cursor and exit alternate screen
        print(ANSI.showCursor, terminator: "")
        print(ANSI.exitAltScreen, terminator: "")
        fflush(stdout)
    }
    
    func readKey() -> String? {
        var buffer = [UInt8](repeating: 0, count: 3)
        let bytesRead = read(STDIN_FILENO, &buffer, 3)
        
        guard bytesRead > 0 else { return nil }
        
        // Handle arrow keys (escape sequences)
        if bytesRead == 3 && buffer[0] == 27 && buffer[1] == 91 {
            switch buffer[2] {
            case 65: return "up"
            case 66: return "down"
            case 67: return "right"
            case 68: return "left"
            default: return nil
            }
        }
        
        // Handle regular keys
        if bytesRead == 1 {
            switch buffer[0] {
            case 32:  return "space"  // Space bar
            case 113: return "q"      // q
            case 112: return "p"      // p
            case 99:  return "c"      // c (hold)
            case 122: return "z"      // z (rotate left)
            case 120: return "x"      // x (rotate right)
            case 3:   return "ctrl-c" // Ctrl+C
            default:  return nil
            }
        }
        
        return nil
    }
}
