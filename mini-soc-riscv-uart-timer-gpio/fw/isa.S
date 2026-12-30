# =============================================================================
# Directed test of traps, CSRs, FENCE.I and WFI. All expected values are written by hand
# from the RISC-V privileged specification. Result at 0x20003FF0: 1 = passed,
# otherwise 0x100 + number of the first failed check.
# =============================================================================
    .option norvc
    .section .text.start
    .globl _start
    .equ RES, 0x20003FF0
    .equ TIMER, 0x40001000

    .macro CHECK reg, value          # gp counts the checks
    addi gp, gp, 1
    li   t6, \value
    bne  \reg, t6, fail
    .endm
    # one instruction must trap: s1 = expected mepc, the handler stores the CSRs in s2, s3, s4
    .macro TRAPS cause, tval, insn:vararg
    la   s1, 99f
    li   s2, 0
99: \insn
    CHECK s2, \cause
    addi gp, gp, 1
    bne  s3, s1, fail
    CHECK s4, \tval
    .endm

_start:
    li   gp, 0
    li   s5, 0
    li   s6, 4
    csrw mscratch, x0
    la   t0, handler
    csrw mtvec, t0
    li   sp, 0x20003F00
    li   a0, 0x20002000

    # ------------------------------------------------ exceptions
    TRAPS 11, 0, ecall
    la   s1, 1f                               # EBREAK: mtval = its own address
1:  ebreak
    CHECK s2, 3
    addi gp, gp, 2
    bne  s3, s1, fail
    bne  s4, s1, fail
    TRAPS 2, 0x00000000, .word 0
    TRAPS 2, 0xFFFFFFFF, .word 0xFFFFFFFF
    TRAPS 2, 0x02B50533, .word 0x02B50533     # MUL: this core has no M extension
    TRAPS 2, 0x40001013, .word 0x40001013     # SLLI with a wrong upper part
    TRAPS 2, 0x00003003, .word 0x00003003     # LD exists only in RV64
    TRAPS 2, 0x10200073, .word 0x10200073     # SRET: no supervisor mode
    TRAPS 2, 0xF1401073, csrw mhartid, x0     # read-only CSR
    TRAPS 2, 0x7C002073, csrr x0, 0x7C0       # CSR does not exist
    TRAPS 4, 0x20002001, lh a1, 1(a0)
    TRAPS 4, 0x20002002, lw a1, 2(a0)
    TRAPS 6, 0x20002003, sh a1, 3(a0)
    TRAPS 6, 0x20002001, sw a1, 1(a0)
    li   a2, 0x30000000
    TRAPS 5, 0x30000010, lw a1, 16(a2)        # no device: bus error
    TRAPS 7, 0x30000011, sb a1, 17(a2)
    TRAPS 7, 0x00000040, sw a1, 0x40(x0)      # the ROM cannot be written
    li   a2, 0x40000100
    TRAPS 5, 0x40000100, lw a1, 0(a2)         # error that comes from an APB slave
    TRAPS 7, 0x40000102, sb a1, 2(a2)
    li   a2, 0x20002002
    TRAPS 0, 0x20002002, jr a2                # misaligned target: the jump itself traps
    li   a1, 77
    li   a2, 0x20002002
    TRAPS 0, 0x20002006, jalr a1, 4(a2)
    CHECK a1, 77                              # and does not write its register
    li   a1, 55
    li   s11, 0x50000000
    TRAPS 5, 0x50000000, lw a1, 0(s11)
    CHECK a1, 55                              # a failed load does not write either
    # a jump to nowhere: mepc is the target, the handler returns to s5
    la   s5, 1f
    li   a2, 0x80000000
    jr   a2
1:  CHECK s2, 1
    CHECK s3, 0x80000000
    CHECK s4, 0x80000000
    li   s5, 0

    # A faulting store directly in front of instructions that must not have an effect
    li   a1, 5
    li   a3, 0x20002000
    sw   a1, 0(a3)
    li   a2, 0x30000000
    li   s6, 12                               # the handler skips 3 instructions
    li   a4, 9
    sw   a1, 0(a2)
    sw   x0, 0(a3)
    csrw mscratch, a4
    li   s6, 4
    lw   a1, 0(a3)
    CHECK a1, 5
    csrr a1, mscratch
    CHECK a1, 0

    # ------------------------------------------------ CSRs
    csrr a1, misa
    CHECK a1, 0x40000100
    csrr a1, mstatus
    CHECK a1, 0x1880                          # after MRET: MPIE = 1, MIE back to 0
    li   t0, -1
    csrw mie, t0
    csrr a1, mie
    CHECK a1, 0x880
    csrw mie, x0
    csrw mepc, t0
    csrr a1, mepc
    CHECK a1, 0xFFFFFFFC
    li   t0, 0x12345678
    csrw mscratch, t0
    csrrs a1, mscratch, x0
    CHECK a1, 0x12345678
    csrrci a1, mscratch, 0x18
    csrrsi a2, mscratch, 7
    CHECK a2, 0x12345660
    csrr a2, mscratch
    CHECK a2, 0x12345667
    # counters: the next instruction reads exactly the written value
    csrwi minstret, 10
    csrr a1, minstret
    csrr a2, minstret
    CHECK a1, 10
    CHECK a2, 11
    li   t0, -1
    csrw minstreth, x0
    csrw minstret, t0
    csrr a1, minstret
    csrr a2, minstret
    csrr a3, minstreth
    CHECK a1, 0xFFFFFFFF
    CHECK a2, 0
    CHECK a3, 1
    csrw mcycleh, x0
    csrw mcycle, t0
    csrr a1, mcycle
    csrr a2, mcycle
    csrr a3, mcycleh
    CHECK a1, 0xFFFFFFFF
    CHECK a2, 0
    CHECK a3, 1

    # ------------------------------------------------ FENCE.I: change an instruction
    la   t0, 2f
    li   t1, 0x02A00593                       # li a1, 42
    sw   t1, 0(t0)
    fence.i
2:  li   a1, 1
    CHECK a1, 42

    # ------------------------------------------------ timer interrupt, WFI, vectored mode
    li   s7, TIMER
    li   t0, 40
    sw   t0, 8(s7)
    li   t0, 5
    sw   t0, 0(s7)                            # one shot, interrupt
    li   t0, 0x80
    csrw mie, t0
    li   s8, 0                                # the interrupt handler counts here
    wfi                                       # MIE = 0: wakes up, but no handler runs
    CHECK s8, 0
    csrr a1, mip
    CHECK a1, 0x80
    csrsi mstatus, 8                          # now it is taken, directly behind this one
3:  CHECK s8, 1
    la   t0, 3b
    addi gp, gp, 1
    bne  s3, t0, fail
    CHECK s2, 0x80000007
    li   t0, 5
    sw   t0, 0(s7)
    wfi                                       # MIE = 1: the handler runs, then the program goes on
4:  CHECK s8, 2
    la   t0, 4b
    addi gp, gp, 1
    bne  s3, t0, fail
    la   t0, vectors + 1
    csrw mtvec, t0
    li   s9, 0
    li   t0, 5
    sw   t0, 0(s7)
    wfi
    CHECK s9, 7                               # entry 7 of the table
    CHECK s8, 3
    TRAPS 11, 0, ecall                        # exceptions still go to the base
    CHECK s9, 0

    li   gp, 1
report:
    li   t0, RES
    sw   gp, 0(t0)
5:  j    5b
fail:
    addi gp, gp, 0x100
    j    report

    .balign 4
handler:
    csrr s2, mcause
    csrr s3, mepc
    csrr s4, mtval
    bltz s2, 7f
    beqz s5, 6f
    csrw mepc, s5
    mret
6:  add  t5, s3, s6
    csrw mepc, t5
    mret
7:  li   t5, TIMER
    li   t4, 1
    sw   t4, 0x14(t5)
    addi s8, s8, 1
    mret
    .balign 64
vectors:
    j    v0
    .rept 6
    j    fail
    .endr
    li   s9, 7
    j    handler
v0: li   s9, 0
    j    handler
