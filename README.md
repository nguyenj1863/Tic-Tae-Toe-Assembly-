## Tic-Tac-Toe.X68

A simple two–player Tic-Tac-Toe game written in Motorola 68000 assembly, 
designed for an Easy68K-style simulator (uses `TRAP #15` OS tasks for I/O).

### Demo (text UI)
```
 1 | 2 | 3
---+---+---
 4 | 5 | 6
---+---+---
 7 | 8 | 9
```
* Players press 1–9 to place their mark.
* X goes first, then Y.
* Press Esc to quit.
* On a win, the program prints “X wins!” or “Y wins!” and halts.

### Features
* Text-mode board rendering in the console using OS traps
* Turn-based input with basic validation (only accepts keys `1–9`)
* Win detection across rows, columns, and diagonals
* Clear separation into subroutines (board setup, display, input, win check)

### Requirements
* A 68000 assembler and simulator that supports Easy68K conventions:
  * `TRAP #15` tasks used:
  * `#5` – read a character (no echo)
  * `#6` – write a character
  * `#11` – set cursor position
  * `#12` – enable/disable keyboard echo
* File extension: .X68 (typical for Easy68K)

### How to Build & Run (Easy68K)
1. Open Tic-Tac-Toe.X68 in the EASy68K editor.
2. Assemble (usually F9 or Assemble menu).
3. Run in the simulator (usually F10 / Run).
4. Follow on-screen prompts:
  * Press 1–9 to choose a square.
  * X moves first; Y follows.
  * Press Esc to exit at any time.

### Controls
* 1-9: place your marl (maps to the grid as shown)
* Esc: exit game

### Source Layout
The file is fully self-contained. Key labels and subroutines:
* **`_MAIN`**: game loop
  * Calls `setup_board`, `display_board`, `get_move`, `line`
* **`setup_board`**: fills the 3×3 board with ASCII digits `1`–`9`
* **`display_board`**: draws the board at the top-left of the console
  * calls `display_row`, `display_line`
* **`display_row`**: prints three squares with separators
* **`display_line`**: prints `---+---+---`
* **`display_square`**: prints the character at the current square
* **`display_char`**: writes a character using `TRAP #15, task #6`
* **`read_char`**: reads a key (no echo) using `TRAP #15, task #5/#12`
* **`get_move`**: reads/validates a move and returns `A0` pointing to the chosen square
* **`line`**: checks all winning lines; prints winner and halts on success

### Memory Map
* Code origin: `ORG $1000`
* Board (9 bytes): `ORG $A000` -> `board ds.b 9`
* Messages: `ORG $A100`
  * `x_wins_msg dc.b 'X wins!',0`  
  * `y_wins_msg dc.b 'Y wins!',0`
 
### Game Flow (High Level)
1. Initialize board to `['1'..'9']`.  
2. Repeat:  
   * Draw board.  
   * **X** move → write `'X'` → draw → check `line`.  
   * **Y** move → write `'Y'` → draw → check `line`.  
3. On a winning line: print message and `SIMHALT`.

### Notes & Known Limitations
* **Draws (cat’s game)** are not detected. If all squares are filled without a win, the loop continues.  
  **Enhancement idea**: count moves or scan the board for digits `'1'..'9'`; if none remain and `line` found no winner, print `"Draw!"` and halt.  

* **Square reuse**: `get_move` rejects positions not in `1..9`. It also tries to prevent overwriting marks, but there’s a small issue:
  * If a square already contains `'Y'`, the code branches to `end_game` instead of re-prompting.  
    **Fix**: change the `beq end_game` after `cmp.b #'Y',(a0)` to `beq get_move` to re-ask for input.  

* This program assumes an OS providing the Easy68K `TRAP #15` task interface.

### OS Trap Reference (used here)
* **Set cursor**: `D0.B = 11`, `D1.W = (col<<8) | row`, `TRAP #15`  
* **Put char**: `D0.B = 6`,  `D1.B = ASCII`,             `TRAP #15`  
* **Get char**: `D0.B = 5`,  returns `D1.B = ASCII`,     `TRAP #15`  
* **Echo off/on**: `D0.B = 12`, `D1.B = 0/1`,            `TRAP #15`

## Author
**John Nguyen** — Basic Tic-Tac-Toe in 68k assembly for learning, fun, and nostalgia.
