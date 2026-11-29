# Lab 4 Assessment: Waveform Analysis and Instruction Cycle

- **Student Name:** Shourya Pratap Singh
- **Roll Number:** 2501010030
- **Course:** Nand to Tetris – I (ETCCNT301)
- **Institution:** School of Engineering & Technology, K.R. Mangalam University, Gurugram

---

## Repository Contents

- `WaveformTest.asm` — 6-instruction equality and conditional jump program used for cycle-accurate ALU/control signal tracing
- `IO_Poll.asm` — Memory-mapped I/O polling routine reading `@KBD` (`0x6000`) and writing pixels to `@SCREEN` (`0x4000`)

---

## 1. 6-Cycle Waveform Trace of ALU & Control Signals

**Initial Memory Setup (`WaveformTest.asm`):** `RAM[0] = 4`, `RAM[1] = 4`.

| Clock Cycle         | `pc` | `instruction` (ASM) | `loadA` | `loadD` | `writeM` | `aluOut` | `zr` | `ng` | `pcLoad` | Cycle Annotation                                               |
| :------------------ | :--- | :------------------ | :------ | :------ | :------- | :------- | :--- | :--- | :------- | :------------------------------------------------------------- |
| **Cycle 1 (`t=1`)** | `0`  | `@0`                | `1`     | `0`     | `0`      | `X`      | `X`  | `X`  | `0`      | Loads `0` into `A`; `addressM` points to `RAM[0]`.             |
| **Cycle 2 (`t=2`)** | `1`  | `D=M`               | `0`     | `1`     | `0`      | `4`      | `0`  | `0`  | `0`      | `selectM=1` reads `inM=4`; ALU outputs `4` into `D`.           |
| **Cycle 3 (`t=3`)** | `2`  | `@1`                | `1`     | `0`     | `0`      | `X`      | `X`  | `X`  | `0`      | Loads `1` into `A`; `addressM` points to `RAM[1]`.             |
| **Cycle 4 (`t=4`)** | `3`  | `D=D-M`             | `0`     | `1`     | `0`      | `0`      | `1`  | `0`  | `0`      | Computes `4 - 4 = 0`; ALU asserts zero flag `zr = 1`.          |
| **Cycle 5 (`t=5`)** | `4`  | `@8`                | `1`     | `0`     | `0`      | `X`      | `X`  | `X`  | `0`      | Loads jump target `8` into `A` (`outA = 8`).                   |
| **Cycle 6 (`t=6`)** | `5`  | `D;JEQ`             | `0`     | `0`     | `0`      | `0`      | `1`  | `0`  | `1`      | `j2=1` AND `zr=1` $\rightarrow$ `pcLoad=1`; `PC` jumps to `8`. |

---

## 2. Fetch–Decode–Execute Timing Validation

In the single-cycle unpipelined Hack CPU, **Fetch** and **Decode** propagate combinationally within clock cycle `t`, while **Execute** commits state into sequential registers (`ARegister`, `DRegister`, `PC`, `RAM`) on the rising clock edge `t + 1`:

| Instruction              | Fetch Completes                                                | Decode Completes                                                    | Execute Completes (Latched)                                                    | Signal Behavior                                                      |
| :----------------------- | :------------------------------------------------------------- | :------------------------------------------------------------------ | :----------------------------------------------------------------------------- | :------------------------------------------------------------------- |
| **1. `@0` (Cycle 1)**    | `t = 1.0+` (`pc=0` addresses `ROM32K[0]`, outputting `0x0000`) | `t = 1` combinational settle (`isAInstruction=1`, `loadA=1`)        | **Rising edge `t = 2`** (`outA` latches `0`, `pc` increments to `1`)           | `addressM` transitions to `0` at the start of Cycle 2.               |
| **2. `D=M` (Cycle 2)**   | `t = 2.0+` (`pc=1` addresses `ROM32K[1]`, outputting `0xFC10`) | `t = 2` combinational settle (`selectM=1`, `loadD=1`, ALU `110000`) | **Rising edge `t = 3`** (`DRegister` latches `aluOut=4`, `pc` becomes `2`)     | `D` register steps from `0` to `4` at `t = 3`.                       |
| **3. `D=D-M` (Cycle 4)** | `t = 4.0+` (`pc=3` addresses `ROM32K[3]`, outputting `0xF4D0`) | `t = 4` combinational settle (`selectM=1`, `loadD=1`, ALU `010011`) | **Rising edge `t = 5`** (`DRegister` latches `0`, `zr` stays `1` during `t=4`) | `aluOut` drops to `0` and `zr` rises from `0` to `1` within Cycle 4. |

---

## 3. Critical Role of ALU Flags (`zr`, `ng`) & Fault Impact

In conditional branching (`D;JEQ`, `D;JGT`, `D;JLT`), `CPU.hdl` evaluates `zr` (`aluOut == 0`), `ng` (`aluOut < 0`), and `pos = !(zr || ng)` (`aluOut > 0`) to assert `pcLoad`:

1. **Stuck-at-0 `zr` Fault (`zr = 0` always):**
   - During `D=D-M` when `i == N` (`aluOut = 0`), `jeq = And(instruction[1], zr)` remains `0`, preventing `D;JEQ` from jumping to `@END_LOOP`.
   - **Impact:** Causes an **infinite loop** and out-of-bounds memory corruption as the loop counter continues incrementing past the buffer boundary.
2. **Inverted `ng` Sign Fault (`ng = ~aluOut[15]`):**
   - Positive subtraction results (`i - N > 0`) falsely set `ng = 1` and force `pos = 0`.
   - **Impact:** Inverts signed comparisons (`D;JGT` branches when `i < N` and fails when `i > N`), corrupting array bounds checks and control flow.

---

## 4. Machine-Level Stack & Binary Analysis of Memory-Mapped I/O

Using `IO_Poll.asm` (`@24576`, `D=M`, `@POLL`, `D;JEQ`, `@16384`, `M=-1`):

1. **Keyboard Read (`@24576` $\rightarrow$ `D=M`):**
   - `@24576` encodes as `0110000000000000` (`0x6000`).
   - `ARegister` outputs 15-bit `addressM = 110_0000_0000_0000` (`address[13..14] = 11`).
   - In `Memory.hdl`, `Mux4Way16` (`sel = 11`) selects `kbdOut`, routing the 16-bit key scan code onto `inM` and into `DRegister`.
2. **Screen Write (`@16384` $\rightarrow$ `M=-1`):**
   - `@16384` encodes as `0100000000000000` (`0x4000`).
   - `ARegister` outputs `addressM = 100_0000_0000_0000` (`address[13..14] = 10`).
   - On `M=-1` (`1110111010001000`), `CPU.hdl` asserts `writeM = 1` and drives `outM = 1111111111111111`.
   - In `Memory.hdl`, `DMux4Way` (`sel = 10`) asserts `loadScreen = 1` (keeping `loadRam = 0`), writing `0xFFFF` into `Screen` word `0` (`address[0..12] = 0`) and turning pixels `(0,0)` through `(0,15)` black.

---

## 5. Hack Assembler Toolchain vs. Real-World C Toolchain

| Dimension         | Hack Toolchain (`Nand2Tetris`)                                                           | Real-World Toolchain (`GCC / Clang + OS`)                                                                         |
| :---------------- | :--------------------------------------------------------------------------------------- | :---------------------------------------------------------------------------------------------------------------- |
| **Input Source**  | Single symbolic `.asm` file                                                              | Multi-file `.c` / `.cpp` source + headers                                                                         |
| **Compilation**   | None (starts at assembly)                                                                | Preprocessor $\rightarrow$ Compiler (`.c` $\rightarrow$ `.s` target assembly)                                     |
| **Assembler**     | Two-pass script resolves labels & variables directly to fixed physical ROM/RAM addresses | Produces relocatable **Object Files** (`.o` / `.obj`) with unresolved symbol tables                               |
| **Linker**        | **None** (no multi-file linking or libraries)                                            | **Linker (`ld`)** merges `.o` files + static/shared libraries (`.a`/`.so`) and resolves external symbols          |
| **Binary Format** | Raw ASCII `0`/`1` text file (`.hack`) mapped to `ROM[0]`                                 | Structured executable (**ELF** on Linux, **PE** on Windows) with `.text`, `.data`, `.bss` sections                |
| **Loader**        | Simulator loads `.hack` directly into `ROM32K[0]`                                        | **OS Loader** maps virtual memory pages, runs dynamic linker (`ld.so`), sets up stack/heap, and jumps to `_start` |

### Toolchain Flow Diagram

```text
1. HACK ASSEMBLER TOOLCHAIN (Single-File, Physical Addressing)
  [ Program.asm ]
         │
         ▼
  ┌──────────────────────────────────────────────────────────┐
  │ Hack Assembler (Two-Pass)                                │
  │  • Pass 1: Strip comments, map (LABELS) -> ROM addresses │
  │  • Pass 2: Allocate vars -> RAM[16+], emit 16-bit words  │
  └──────────────────────────────────────────────────────────┘
         │
         ▼
  [ Program.hack ]  ──(Direct Load at ROM[0])──►  [ Hack ROM32K / CPU ]


2. REAL-WORLD C TOOLCHAIN (Multi-File, Relocatable Virtual Addressing)
  [ main.c ]          [ math.c ]
      │                   │
      ▼ (Preprocessor & Compiler: gcc -S)
  [ main.s ]          [ math.s ]        (Target Assembly: x86-64 / ARM64)
      │                   │
      ▼ (Assembler: as)
  [ main.o ]          [ math.o ]        (Relocatable Object Files + Symbol Tables)
      └─────────┬─────────┘
                │       ◄── [ libc.a / Static Libraries ]
                ▼
  ┌──────────────────────────────────────────────────────────┐
  │ Linker (ld)                                              │
  │  • Combines .text, .data, .bss sections                  │
  │  • Resolves external symbols across object files         │
  └──────────────────────────────────────────────────────────┘
                │
                ▼
       [ a.out / app.exe ]              (ELF / PE Executable Binary on Disk)
                │
                ▼
  ┌──────────────────────────────────────────────────────────┐
  │ OS Loader (execve / Dynamic Linker ld.so)                │
  │  • Allocates virtual address space, stack & heap         │
  │  • Maps shared libraries (.so / .dll) into RAM           │
  │  • Transfers control (PC) to entry point (_start -> main)│
  └──────────────────────────────────────────────────────────┘
                │
                ▼
       [ Running Process on OS ]
```
