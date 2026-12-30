# Start of every C program in RAM
    .section .text.start
    .globl _start
_start:
    la   sp, __stack_top
    la   t0, trap_entry             # weak: only programs with interrupts define it
    csrw mtvec, t0
    la   t0, __bss_start
    la   t1, __bss_end
1:  bgeu t0, t1, 2f
    sw   zero, 0(t0)
    addi t0, t0, 4
    j    1b
2:  call main
3:  j    3b
    .weak trap_entry
trap_entry: j trap_entry
