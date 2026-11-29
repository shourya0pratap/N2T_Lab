// IO_Poll.asm — Memory-mapped Keyboard read (0x6000) & Screen write (0x4000)

(POLL)
@24576      // KBD register (0x6000)
D=M         // Read 16-bit ASCII scan code
@POLL
D;JEQ       // Keep polling while no key is pressed (D == 0)

@16384      // SCREEN base address (0x4000), row 0 col 0..15
M=-1        // Write 1111111111111111 (turn 16 pixels black)

(END)
@END
0;JMP