# NAND TO TETRIS CAPSTONE PROJECT REPORT
## MAKE THE COMPUTER DRAW A BOX

---

### PAGE 1 — PROJECT OVERVIEW

#### Course Information
- **Course Name:** Nand to Tetris – I
- **Course Code:** ETCNTC301 / ETCCNT301
- **Institution:** School of Engineering & Technology, K.R. Mangalam University
- **Assessment Scheme:** Capstone Project (10 Marks, Individual Work)
- **Academic Semester:** Odd Semester 2026–2027

#### Student Information
- **Student Name:** Bhavishya Makhija
- **University Roll Number:** 2501010332
- **Personal Number K:** **32** (Calculated as the last two digits of University Roll Number `2501010332`)

#### Personal Parameter Calculations
| Parameter | Formula | Calculated Value |
| :--- | :--- | :--- |
| **Roll Number** | Given Roll Number | `2501010332` |
| **Personal Number K** | Last two digits of Roll Number | **32** |
| **K mod 3** | $32 \pmod 3$ | **2** (Feature: Duplicate Label Detection) |
| **K mod 4** | $32 \pmod 4$ | **0** |
| **Box Starting Row** | $K$ | **Row 32** |
| **Box Height** | Fixed Specification | **20 screen rows** (Rows 32 to 51) |
| **Box Width in Pixels** | $16 \times ((K \bmod 4) + 1)$ | $16 \times (0 + 1) =$ **16 pixels** (Cols 0 to 15) |
| **16-bit Words per Row** | $(K \bmod 4) + 1$ | **1 word** |
| **Starting Screen Address** | $\text{SCREEN} + (32 \times K)$ | $16384 + (32 \times 32) =$ **17408** |
| **Ending Screen Row** | $K + 19$ | $32 + 19 =$ **Row 51** |
| **Ending Screen Address** | $\text{SCREEN} + (32 \times 51)$ | $16384 + 1632 =$ **18016** |

#### Project Objective
The objective of this Capstone Project is to design, construct, integrate, and verify a complete working computer system from fundamental logic gates up to an interactive assembly language application. The project encompasses three primary milestones:
1. **Part A (Hardware Layer):** Building and verifying the Hack Computer platform in Hardware Description Language (HDL), integrating `CPU.hdl`, `Memory.hdl`, and `Computer.hdl`.
2. **Part B (Software Toolchain Layer):** Developing an independent, fully-featured two-pass Hack Assembler in Python (`assembler.py`) supporting predefined symbols, label resolution, dynamic variable allocation starting at RAM[16], and a customized diagnostic feature ($K \bmod 3 = 2$: Duplicate Label Detection).
3. **Part C (Application Layer):** Authoring `Box.asm` in Hack Assembly Language to continuously monitor the keyboard register (`KBD`, RAM[24576]), dynamically drawing a 16×20 black box starting at Row 32 while any key is pressed, and cleanly erasing it when released.

#### The Hack Computer Architecture
The Hack computer is a 16-bit Von Neumann architecture consisting of a Central Processing Unit (CPU), an instruction memory (ROM32K), and a unified data memory space (Memory, 32K words) encompassing 16K of General RAM, 8K of Memory-Mapped Screen space (256 rows × 512 pixels), and a Memory-Mapped Keyboard input register.

---

### PAGE 2 — COMPUTER ARCHITECTURE AND ASSEMBLER

#### 1. Hardware Architecture Implementation

##### A. CPU.hdl
The Hack CPU integrates an Arithmetic Logic Unit (ALU), two programmer-visible 16-bit registers (A-register and D-register), a 15-bit Program Counter (PC), and comprehensive decoding logic.
- **Instruction Decoding:** Bit 15 determines the instruction class. A `0` indicates an A-instruction (`@value`), loading a 15-bit constant into the A-register. A `1` signifies a C-instruction (`111accccccdddjjj`), controlling the ALU operation (`c1..c6`), source selection (`a`), destinations (`d1..d3`), and jump conditions (`j1..j3`).
- **ALU and Multiplexing:** The ALU computes operations between the D-register (x-input) and either the A-register or external memory `inM` (y-input, selected by bit 12).
- **Control Flags and Program Counter:** Destination bits route results to `outM` (writeM if d3=1), `D-register` (load if d2=1), and `A-register` (load if d1=1 or A-instruction). Jump logic checks ALU zero (`zr`) and negative (`ng`) status against jump bits (`j1, j2, j3`), setting `PC.load=1` upon taken branch; otherwise, `PC.inc=1`. Reset asserts `PC=0`.

##### B. Memory.hdl
`Memory.hdl` manages the 32K address space through address decoding:
- `address[14] == 0`: Routes reads/writes to `RAM16K` (0 to 16383 / `0x0000` to `0x3FFF`).
- `address[14..13] == 10`: Routes reads/writes to `Screen` (16384 to 24575 / `0x4000` to `0x5FFF`).
- `address[14..13] == 11`: Routes reads from the `Keyboard` register (24576 / `0x6000`). Keyboard is read-only; write attempts are safely sinked.
- Output multiplexing is performed using `Mux4Way16` driven by `address[13..14]`.

##### C. Computer.hdl
`Computer.hdl` unifies the top-level system:
- `ROM32K` addresses instructions via `CPU.pc` and delivers `instruction` to the CPU.
- `CPU` reads `Memory.out` via `inM`, emits computed values via `outM`, drives memory write enables via `writeM`, and directs addresses via `addressM`.
- System reset pin connects directly to `CPU.reset`, initiating execution from ROM[0].

#### 2. Two-Pass Python Assembler (`assembler.py`)

The assembler converts Hack assembly programs into 16-bit binary machine code without external dependencies:
- **First Pass (Label Resolution):** The assembler strips comments and whitespace while preserving original 1-based source line numbers. When a label `(LABEL)` is encountered, it is bound to the current ROM instruction address without advancing the counter.
- **Second Pass (Code Generation & Variable Allocation):**
  - **A-instructions (`@symbol`):** Constants (e.g., `@17408`) are directly converted to 15-bit binary with a leading `0`. Predefined symbols (`SCREEN`, `KBD`, `R0-R15`, `SP`, `LCL`, `ARG`, `THIS`, `THAT`) and labels are resolved to their mapped addresses. Unseen user symbols are dynamically allocated sequential RAM addresses starting at `RAM[16]`.
  - **C-instructions (`dest=comp;jump`):** Mnemonic fields are parsed and encoded using the standard Hack binary translation tables, prefixed by `111`.

#### 3. Personal K-Based Feature ($K \bmod 3 = 2$: Duplicate Label Detection)
Because $K = 32$ and $32 \pmod 3 = 2$, the assembler implements duplicate label detection:
- During the first pass, every label declaration is registered alongside its source line number in a declaration map.
- If a subsequent declaration of the same label occurs, the assembler issues an explicit warning specifying both line numbers:
  `Warning: Duplicate label 'LOOP' found at line 13. First definition is at line 6.`
- The assembler preserves the initial declaration address in the symbol table (avoiding silent overwrites) and continues safe assembly according to university specifications.

---

### PAGE 3 — BOX PROGRAM (`Box.asm`)

#### 1. Geometric and Memory Calculations for $K = 32$
- **Screen Geometry:** 256 rows × 512 pixels. Each row consists of 32 words (each word represents 16 horizontal pixels).
- **Box Dimensions:**
  - Starting row = $K = 32$.
  - Height = 20 screen rows (Rows 32 to 51 inclusive).
  - Width = $16 \times ((K \bmod 4) + 1) = 16 \times (0 + 1) = 32$ pixels.
  - Words per row = 1 word (Word 0 and  of each row).
- **Memory Address Mapping:**
  - Row 32 starts at: $\text{SCREEN} + (32 \times 32) = 16384 + 1024 =$ **17408**.
  - Row 51 starts at: $\text{SCREEN} + (32 \times 60) = 16384 + 1632 = 18016$.
  - Ending word of the box (Row 51, Word 0) = **18016**.

#### 2. Keyboard Input and Dynamic Display Algorithm
The program executes an infinite real-time polling loop:
```text
                  +-------------------------+
                  |    Read RAM[KBD]        |
                  |     (Addr 24576)        |
                  +------------+------------+
                               |
                        [KBD == 0 ?]
                        /          \
                   YES /            \ NO (Key Pressed)
                      v              v
            +----------------+ +-----------------+
            | Set color = 0  | | Set color = -1  |
            | (White/Erase)  | | (Black/Draw)    |
            +-------+--------+ +--------+--------+
                    \                  /
                     \                /
                      v              v
              +-------------------------------+
              | row_addr = 17408 (Row 32)     |
              | rows_left = 20                |
              +---------------+---------------+
                              |
                     +--------v--------+
            +------->| rows_left <= 0? |----+ YES (Finished Frame)
            |        +--------+--------+    |
            |              NO |             v
            |                 v      +---------------+
            |  RAM[row_addr]     = color     | Jump back to  |
            |  RAM[row_addr + 1] = color     |  MAIN_LOOP    |
            |  row_addr  = row_addr + 32     +---------------+
            |  rows_left = rows_left - 1
            +-----------------+
```

#### 3. Hack Assembly Implementation Highlights
- **Keyboard Detection:**
  ```assembly
  (MAIN_LOOP)
      @KBD
      D=M
      @KEY_PRESSED
      D;JNE
  (KEY_RELEASED)
      @color
      M=0
      @DRAW_BOX
      0;JMP
  (KEY_PRESSED)
      @color
      M=-1
  ```
- **Row Drawing & Pointer Arithmetic:**
  ```assembly
  (ROW_LOOP)
      @rows_left
      D=M
      @MAIN_LOOP
      D;JLE
      @color
      D=M
      @row_addr
      A=M
      M=D         // Word 0 (Cols 0..15)
      @row_addr
      A=M+1
      M=D         //  (Cols 0..15)
      @32
      D=A
      @row_addr
      M=D+M       // Advance by 32 words to next row
      @rows_left
      M=M-1
      @ROW_LOOP
      0;JMP
  ```

---

### PAGE 4 — TESTING, VERIFICATION AND LEARNING

#### 1. HDL Verification Plan

The repository includes HDL test scripts and comparison files for the custom CPU, Memory, and Computer chips. These tests have **not** been executed against this personalized archive in the preparation environment. Before submission, open the official Nand2Tetris Hardware Simulator, load each relevant `.tst` file, run it, and retain fresh simulator output. Do not report a test as passed until the simulator confirms the comparison.

#### 2. Verification Status for the K=32 Adaptation

The following checks were performed while preparing this personalized version:

| Check | Result |
| :--- | :--- |
| Roll number and K calculation | Verified: roll `2501010332`, K = 32 |
| K-dependent feature | Verified: 32 mod 3 = 2; duplicate-label warnings are enabled |
| K-dependent geometry | Verified: 32 mod 4 = 0; one 16-bit word (16 pixels) per row |
| Screen memory mapping | Verified: start address 17408; final row base 18016 |
| `Box.asm` assembly | Successful: 35 valid 16-bit instructions generated |
| Duplicate-label test fixture | Successful: two duplicate-label warnings emitted |
| Official HDL and CPU Emulator suites | Not run in this preparation environment; must be run locally before final submission |
| `BoxTest.tst` and `BoxTest.cmp` | Test and expected comparison data prepared; execute in the official CPU Emulator to confirm |

The earlier starter repository contained simulator logs and comparison artifacts. Those artifacts have not been treated as proof that this K=32 adaptation passed the official simulators. Run the HDL and CPU Emulator test suites against this version and retain fresh output from your own run.

#### 3. Box Program Test Procedure

1. Assemble `Box.asm` to regenerate `Box.hack` using `python assembler.py Box.asm Box.hack`.
2. Open the official Nand2Tetris CPU Emulator and load `Box.hack`.
3. Run the program with keyboard input released, then press and release a key.
4. Run `BoxTest.tst` and compare the output with `BoxTest.cmp`.
5. Confirm that the program writes only one screen word on each row from row 32 through row 51, beginning at address 17408 and ending at address 18016.

#### 4. Assembly Implementation Note

The row pointer advances by 32 words after each screen row because the Hack screen has 512 pixels per row and each 16-bit screen word represents 16 pixels. The assembly instruction `M=D+M` adds this row stride to the current address. The rectangle writes one word per row because `K mod 4 = 0`.

#### 5. Conclusion
This Capstone Project adaptation specifies the hardware, assembler, and machine-level graphics components. The K=32 calculations and assembler generation were checked during preparation. Official simulator tests remain to be run on this personalized version before submission.


### Adaptation and attribution note
This implementation was customized from a supplied starter repository. The student should disclose the source and verify that reuse complies with the course's individual-work and attribution requirements.
