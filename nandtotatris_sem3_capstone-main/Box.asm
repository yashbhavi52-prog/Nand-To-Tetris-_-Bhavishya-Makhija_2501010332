// Box.asm
// Student: Bhavishya Makhija | Roll No: 2501010332 | K = 32
// Starts at row 50, 20 rows tall (rows 50..69).
// Width = 16 * ((50 mod 4) + 1) = 48 pixels = 3 words.
// First word address = SCREEN + 32*50 = 16384 + 1600 = 17984.
// Any key pressed -> black; no key -> white (disappears).

(MAIN)
    @KBD
    D=M
    @PRESSED
    D;JNE

    @color
    M=0
    @DRAW
    0;JMP

(PRESSED)
    @color
    M=-1

(DRAW)
    @SCREEN
    D=A
    @1600
    D=D+A
    @addr
    M=D
    @20
    D=A
    @rows
    M=D

(ROW)
    @color
    D=M
    @addr
    A=M
    M=D

    @addr
    M=M+1
    @color
    D=M
    @addr
    A=M
    M=D

    @addr
    M=M+1
    @color
    D=M
    @addr
    A=M
    M=D

    @addr
    M=M+1
    @29
    D=A
    @addr
    M=D+M

    @rows
    M=M-1
    D=M
    @ROW
    D;JGT

    @MAIN
    0;JMP
