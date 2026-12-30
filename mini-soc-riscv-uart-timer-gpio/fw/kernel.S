# Start-up code and trap handler for the random programs (see tb/rand_prog.vh)
    .option norvc
    .equ REGS, 0x20000E00
    .equ CODE, 0x20001000
    .globl _start
_start:
    li   x31, REGS
    la   x1, vectors
    lw   x2, 128(x31)
    or   x1, x1, x2
    csrw mtvec, x1
    li   x1, 0x20000E00             # small stack of the handler, below the table
    csrw mscratch, x1
    li   x1, 0x0C000000             # PLIC: priorities 1, 2, 3 and all sources enabled
    li   x2, 1
    sw   x2, 4(x1)
    li   x2, 2
    sw   x2, 8(x1)
    li   x2, 3
    sw   x2, 12(x1)
    li   x1, 0x0C002000
    li   x2, 0xE
    sw   x2, 0(x1)
    li   x1, 0x880
    csrw mie, x1
    csrw mcycle, x2
    csrwi mstatus, 8
    .irp r, 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
    lw   x\r, 4*\r(x31)
    .endr
    j    _start + 0x1000             # CODE

    .balign 64
vectors:                            # direct mode: all traps, vectored mode: exceptions
    .rept 12
    j    handler
    .endr

handler:
    csrrw x2, mscratch, x2
    addi x2, x2, -16
    sw   x5, 0(x2)
    sw   x6, 4(x2)
    sw   x7, 8(x2)
    csrr x5, mcause
    csrr x6, mepc
    csrr x7, mtval
    csrr x7, mstatus
    bltz x5, irq
    addi x5, x5, -1
    beqz x5, 1f
    addi x6, x6, 4                  # skip the instruction
    j    2f
1:  andi x6, x6, 0x7FC              # jumped to nowhere: go back into the program
    li   x5, CODE
    add  x6, x6, x5
2:  csrw mepc, x6
    j    done
irq:
    andi x5, x5, 15
    addi x5, x5, -7
    bnez x5, ext
    li   x5, 0x40001000             # timer: stop it and clear the flag
    sw   x0, 0(x5)
    li   x6, 1
    sw   x6, 0x14(x5)
    j    done
ext:
    li   x5, 0x0C200000
    lw   x6, 4(x5)                  # claim
    li   x7, 1
    bne  x6, x7, 1f
    li   x7, 0x40000000             # UART: read one byte, switch the interrupt off
    lw   x5, 0(x7)
    sw   x0, 8(x7)
    j    2f
1:  li   x7, 2
    bne  x6, x7, 2f
    li   x7, 0x40001100             # GPIO: disable, then clear
    sw   x0, 0x14(x7)
    li   x5, -1
    sw   x5, 0x20(x7)
2:  li   x5, 0x0C200000
    sw   x6, 4(x5)                  # complete
done:
    lw   x5, 0(x2)
    lw   x6, 4(x2)
    lw   x7, 8(x2)
    addi x2, x2, 16
    csrrw x2, mscratch, x2
    mret
