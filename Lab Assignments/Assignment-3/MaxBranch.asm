// MaxBranch.asm: Sets RAM[2] = max(RAM[0], RAM[1])
@0
D=M         // D = RAM[0]
@1
D=D-M       // D = RAM[0] - RAM[1]
@R0_GREATER
D;JGT       // If (RAM[0] - RAM[1]) > 0, jump to R0_GREATER

@1
D=M         // Else D = RAM[1]
@STORE
0;JMP       // Unconditional jump to STORE

(R0_GREATER)
@0
D=M         // D = RAM[0]

(STORE)
@2
M=D         // RAM[2] = max value

(END)
@END
0;JMP