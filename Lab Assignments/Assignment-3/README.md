# Lab 3 Assessment: CPU Architecture and Diagnostic Testing

- **Student Name:** Shourya Pratap Singh
- **Roll Number:** 2501010030
- **Course:** Nand to Tetris – I (ETCCNT301)
- **Institution:** School of Engineering & Technology, K.R. Mangalam University, Gurugram

---

## Repository Contents

- `Arithmetic.asm` — Evaluates `RAM[2] = (RAM[0] + RAM[1]) - 5`
- `MaxBranch.asm` — Conditional jump branching (`D;JGT`) to compute `RAM[2] = max(RAM[0], RAM[1])`
- `SumLoop.asm` — Iterative loop computing `RAM[1] = 1 + 2 + ... + RAM[0]`
- `CPU.hdl` — Complete 16-bit Hack CPU implementation
- `Memory.hdl` — Unified data/I/O memory map (`RAM16K`, `Screen`, `Keyboard`)
- `Computer.hdl` — Top-level stored-program Hack computer (`ROM32K`, `CPU`, `Memory`)

---

## 1. Hack Assembly Programs (Verified on CPU Emulator)

### (a) Arithmetic Operations (`Arithmetic.asm`)

Computes `RAM[2] = (RAM[0] + RAM[1]) - 5`.  
**Test Case:** `RAM[0] = 12`, `RAM[1] = 8` $\rightarrow$ `RAM[2] = 15`.

### (b) Conditional Branching (`MaxBranch.asm`)

Subtracts `RAM[1]` from `RAM[0]` and branches using `D;JGT` to store the larger value in `RAM[2]`.  
**Test Case:** `RAM[0] = 25`, `RAM[1] = 42` $\rightarrow$ `RAM[2] = 42`.

### (c) Iterative Loop (`SumLoop.asm`)

Accumulates `sum` in `RAM[17]` from `i = 1` (`RAM[16]`) up to `N` (`RAM[0]`), terminating via `D;JGT` when `i - N > 0`, and writes the result to `RAM[1]`.  
**Test Case:** `RAM[0] = 10` $\rightarrow$ `RAM[1] = 55`.

---

## 2. Hand-Encoded Binary Translations

### Bit Layouts

- **A-Instruction (`@value`):** `0 vvv vvvv vvvv vvvv` (MSB `0` + 15-bit unsigned constant)
- **C-Instruction (`dest=comp;jump`):** `111 a c1c2c3c4c5c6 d1d2d3 j1j2j3`

### Program 1: Basic Addition (`RAM[0] = 5 + 3`)

| ROM | Assembly | Type   | 16-Bit Binary      | Field Breakdown (`111` \| `a` \| `c1..c6` \| `d1..d3` \| `j1..j3`)        |
| :-- | :------- | :----- | :----------------- | :------------------------------------------------------------------------ |
| `0` | `@5`     | A-inst | `0000000000000101` | Opcode `0` \| Value `5` (`000000000000101`)                               |
| `1` | `D=A`    | C-inst | `1110110000010000` | `111` \| `a=0` \| `comp=110000` (`A`) \| `dest=010` (`D`) \| `jump=000`   |
| `2` | `@3`     | A-inst | `0000000000000011` | Opcode `0` \| Value `3` (`000000000000011`)                               |
| `3` | `D=D+A`  | C-inst | `1110000010010000` | `111` \| `a=0` \| `comp=000010` (`D+A`) \| `dest=010` (`D`) \| `jump=000` |
| `4` | `@0`     | A-inst | `0000000000000000` | Opcode `0` \| Value `0` (`000000000000000`)                               |
| `5` | `M=D`    | C-inst | `1110001100001000` | `111` \| `a=0` \| `comp=001100` (`D`) \| `dest=001` (`M`) \| `jump=000`   |

### Program 2: Conditional Branching (`MaxBranch.asm`)

Resolved label addresses: `(R0_GREATER)` = ROM `10`, `(STORE)` = ROM `12`, `(END)` = ROM `14`.

| ROM  | Assembly              | Type   | 16-Bit Binary      | Field Breakdown (`111` \| `a` \| `c1..c6` \| `d1..d3` \| `j1..j3`)        |
| :--- | :-------------------- | :----- | :----------------- | :------------------------------------------------------------------------ |
| `0`  | `@0`                  | A-inst | `0000000000000000` | Opcode `0` \| Value `0`                                                   |
| `1`  | `D=M`                 | C-inst | `1111110000010000` | `111` \| `a=1` \| `comp=110000` (`M`) \| `dest=010` (`D`) \| `jump=000`   |
| `2`  | `@1`                  | A-inst | `0000000000000001` | Opcode `0` \| Value `1`                                                   |
| `3`  | `D=D-M`               | C-inst | `1111010011010000` | `111` \| `a=1` \| `comp=010011` (`D-M`) \| `dest=010` (`D`) \| `jump=000` |
| `4`  | `@10` (`@R0_GREATER`) | A-inst | `0000000000001010` | Opcode `0` \| Value `10`                                                  |
| `5`  | `D;JGT`               | C-inst | `1110001100000001` | `111` \| `a=0` \| `comp=001100` (`D`) \| `dest=000` \| `jump=001` (`JGT`) |
| `6`  | `@1`                  | A-inst | `0000000000000001` | Opcode `0` \| Value `1`                                                   |
| `7`  | `D=M`                 | C-inst | `1111110000010000` | `111` \| `a=1` \| `comp=110000` (`M`) \| `dest=010` (`D`) \| `jump=000`   |
| `8`  | `@12` (`@STORE`)      | A-inst | `0000000000001100` | Opcode `0` \| Value `12`                                                  |
| `9`  | `0;JMP`               | C-inst | `1110101010000111` | `111` \| `a=0` \| `comp=101010` (`0`) \| `dest=000` \| `jump=111` (`JMP`) |
| `10` | `@0`                  | A-inst | `0000000000000000` | Opcode `0` \| Value `0`                                                   |
| `11` | `D=M`                 | C-inst | `1111110000010000` | `111` \| `a=1` \| `comp=110000` (`M`) \| `dest=010` (`D`) \| `jump=000`   |
| `12` | `@2`                  | A-inst | `0000000000000010` | Opcode `0` \| Value `2`                                                   |
| `13` | `M=D`                 | C-inst | `1110001100001000` | `111` \| `a=0` \| `comp=001100` (`D`) \| `dest=001` (`M`) \| `jump=000`   |
| `14` | `@14` (`@END`)        | A-inst | `0000000000001110` | Opcode `0` \| Value `14`                                                  |
| `15` | `0;JMP`               | C-inst | `1110101010000111` | `111` \| `a=0` \| `comp=101010` (`0`) \| `dest=000` \| `jump=111` (`JMP`) |

---

## 3. HDL Architecture & Regression Test Results

- **`CPU.hdl`:** Decodes `instruction[15]` (`0` = A-instruction, `1` = C-instruction), routes ALU control bits (`instruction[6..11]`), selects `A` vs `M` via `instruction[12]`, updates `A`/`D`/`writeM` via `instruction[3..5]`, and evaluates `zr`/`ng` against `instruction[0..2]` to drive `PC.load`. Verified against `CPU.tst` (`Comparison ended successfully`).
- **`Memory.hdl` & `Computer.hdl`:** `Memory.hdl` uses `address[13..14]` to map `0x0000–0x3FFF` to `RAM16K`, `0x4000–0x5FFF` to `Screen`, and `0x6000` to `Keyboard`. `Computer.hdl` wires `ROM32K`, `CPU`, and `Memory`. Verified against `ComputerAdd.tst`, `ComputerMax.tst`, and `ComputerRect.tst` (`Comparison ended successfully`).

---

## 4. Manual Fetch–Decode–Execute Cycle Trace

Tracing the first three consecutive instructions of Program 1 (`@5`, `D=A`, `@3`) from initial reset state (`A = 0`, `D = 0`, `M = 0`, `PC = 0`):

| Cycle / Instruction                          | Phase                                  | Micro-Operations & Control Signals                                                                                                                                                                                                                                                      | Register States After Cycle (`A`, `D`, `M`, `PC`)  |
| :------------------------------------------- | :------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------- |
| **Cycle 1**<br>`@5`<br>(`0000000000000101`)  | **Fetch**<br>**Decode**<br>**Execute** | `ROM32K[0]` outputs `0000000000000101`.<br>`instruction[15] = 0` (A-instruction) $\rightarrow$ `isAInstruction = 1`, `loadA = 1`, `loadD = 0`, `writeM = 0`, `pcLoad = 0`.<br>`Mux16` routes constant `5` into `ARegister`; `PC` increments (`0 + 1`).                                  | `A = 5`<br>`D = 0`<br>`M (RAM[5]) = 0`<br>`PC = 1` |
| **Cycle 2**<br>`D=A`<br>(`1110110000010000`) | **Fetch**<br>**Decode**<br>**Execute** | `ROM32K[1]` outputs `1110110000010000`.<br>`instruction[15] = 1` (C-instruction), `a = 0` (`selectM = 0`), `comp = 110000` (pass `Y`), `d2 = 1` (`loadD = 1`), `jump = 000` (`pcLoad = 0`).<br>ALU passes `outA` (`5`) to `aluOut`; `DRegister` latches `5`; `PC` increments (`1 + 1`). | `A = 5`<br>`D = 5`<br>`M (RAM[5]) = 0`<br>`PC = 2` |
| **Cycle 3**<br>`@3`<br>(`0000000000000011`)  | **Fetch**<br>**Decode**<br>**Execute** | `ROM32K[2]` outputs `0000000000000011`.<br>`instruction[15] = 0` (A-instruction) $\rightarrow$ `isAInstruction = 1`, `loadA = 1`, `loadD = 0`, `writeM = 0`, `pcLoad = 0`.<br>`Mux16` routes constant `3` into `ARegister`; `PC` increments (`2 + 1`).                                  | `A = 3`<br>`D = 5`<br>`M (RAM[3]) = 0`<br>`PC = 3` |
