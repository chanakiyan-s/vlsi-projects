    .section .text.start
    .globl _start
_start:
    li   sp, 0xF000
    j    run
    .org 0x10
    j    .                  # trap vector: no trap is expected here
run:
    call main
    li   t0, 0x80001000     # writing here ends the simulation, the value is the result
    sw   a0, 0(t0)
1:  j    1b
