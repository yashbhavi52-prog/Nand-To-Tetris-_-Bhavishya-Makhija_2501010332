// =============================================================================
// NAND TO TETRIS CAPSTONE - K-32 PERSONALIZED APPLICATION
// Interactive 16 x 20 rectangle controlled by keyboard input
// Student: Bhavishya Makhija | Roll Number: 2501010332
//
// PERSONAL PARAMETER CALCULATIONS
// K = last two digits of roll number = 32
// K mod 3 = 2 -> Duplicate-label diagnostics in the two-pass assembler
// K mod 4 = 0 -> (K mod 4)+1 = 1 word per row = 16 pixels
//
// DISPLAY GEOMETRY
// Start row = K = 32; height = 20 rows (rows 32..51)
// Width = 16 * ((K mod 4)+1) = 16 pixels
// Start address = SCREEN + 32*K = 16384 + 1024 = 17408
// Last row base = SCREEN + 32*(K+19) = 16384 + 1632 = 18016
//
// BEHAVIOUR
// While any key is pressed, draw the rectangle black (-1).
// When no key is pressed, erase it (0).
// =============================================================================

(MAIN_LOOP)
    @KBD
    D=M
    @KEY_PRESSED
    D;JNE

(KEY_RELEASED)
    @color
    M=0
    @DRAW_RECTANGLE
    0;JMP

(KEY_PRESSED)
    @color
    M=-1

(DRAW_RECTANGLE)
    // Initialize the first screen word at row K=32.
    @17408
    D=A
    @row_addr
    M=D

    @20
    D=A
    @rows_left
    M=D

(ROW_LOOP)
    @rows_left
    D=M
    @MAIN_LOOP
    D;JLE

    @color
    D=M
    @row_addr
    A=M
    M=D                 // One 16-pixel word per row (K mod 4 = 0)

    @32
    D=A
    @row_addr
    M=D+M               // Advance one screen row (32 words)

    @rows_left
    M=M-1
    @ROW_LOOP
    0;JMP
