// WaveformTest.asm — 6-cycle ALU & control signal trace
// Precondition: Set RAM[0] = 4 and RAM[1] = 4 before running

@0
D=M         // Cycle 2: D = RAM[0] (4)
@1
D=D-M       // Cycle 4: D = RAM[0] - RAM[1] (0), asserts zr = 1
@EQUAL
D;JEQ       // Cycle 6: j2=1 & zr=1 -> pcLoad=1, jumps to EQUAL (ROM[8])

@2
M=0         // Executed only if RAM[0] != RAM[1]
@END
0;JMP

(EQUAL)
@2
M=1         // RAM[2] = 1 when equal

(END)
@END
0;JMP