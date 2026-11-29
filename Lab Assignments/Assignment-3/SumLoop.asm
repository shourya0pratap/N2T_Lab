// SumLoop.asm: Computes RAM[1] = 1 + 2 + ... + RAM[0]
@i
M=1         // i = 1 (RAM[16])
@sum
M=0         // sum = 0 (RAM[17])

(LOOP)
@i
D=M         // D = i
@0
D=D-M       // D = i - RAM[0]
@STOP
D;JGT       // If i > RAM[0], exit loop

@i
D=M
@sum
M=D+M       // sum = sum + i
@i
M=M+1       // i = i + 1
@LOOP
0;JMP       // Repeat loop

(STOP)
@sum
D=M
@1
M=D         // RAM[1] = final sum

(END)
@END
0;JMP