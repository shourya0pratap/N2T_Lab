// Arithmetic.asm: Computes RAM[2] = (RAM[0] + RAM[1]) - 5
@0
D=M         // D = RAM[0]
@1
D=D+M       // D = RAM[0] + RAM[1]
@5
D=D-A       // D = (RAM[0] + RAM[1]) - 5
@2
M=D         // RAM[2] = D
(END)
@END
0;JMP       // Infinite halt loop