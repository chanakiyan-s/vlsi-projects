# =============================================================================
#  Self-checking RV32I test program for the 5-stage pipeline
#  gp (x3) holds the current test number. On a mismatch we jump to `fail`.
#  Result is written to TOHOST (0x400):   1 = PASS,  (gp<<1)|1 = FAIL in test gp
# =============================================================================

        li   sp, 0x3F0              # stack pointer (top of 4 KB RAM, below tohost area)

# ---------------- 1: ALU R-type + EX->EX forwarding chain ----------------
        li   gp, 1
        li   t0, 5
        li   t1, 7
        add  t2, t0, t1             # 12   (needs t0,t1 via forwarding)
        sub  t3, t2, t0             # 7    (t2 forwarded from EX/MEM)
        add  t4, t3, t2             # 19   (t3 EX/MEM, t2 MEM/WB)
        li   t5, 19
        bne  t4, t5, fail

# ---------------- 2: logic ops ----------------
        li   gp, 2
        li   t0, 0x0F0F
        li   t1, 0x00FF
        and  t2, t0, t1
        li   t3, 0x000F
        bne  t2, t3, fail
        or   t2, t0, t1
        li   t3, 0x0FFF
        bne  t2, t3, fail
        xor  t2, t0, t1
        li   t3, 0x0FF0
        bne  t2, t3, fail
        xori t2, t0, -1
        li   t3, 0xFFFFF0F0
        bne  t2, t3, fail

# ---------------- 3: shifts ----------------
        li   gp, 3
        li   t0, 0x80000001
        slli t1, t0, 4
        li   t2, 0x00000010
        bne  t1, t2, fail
        srli t1, t0, 4
        li   t2, 0x08000000
        bne  t1, t2, fail
        srai t1, t0, 4
        li   t2, 0xF8000000
        bne  t1, t2, fail
        li   t3, 31
        sra  t1, t0, t3
        li   t2, -1
        bne  t1, t2, fail
        srl  t1, t0, t3
        li   t2, 1
        bne  t1, t2, fail

# ---------------- 4: set-less-than signed / unsigned ----------------
        li   gp, 4
        li   t0, -1
        li   t1, 1
        slt  t2, t0, t1             # -1 < 1   -> 1
        li   t3, 1
        bne  t2, t3, fail
        sltu t2, t0, t1             # 0xFFFFFFFF < 1 -> 0
        bnez t2, fail
        slti t2, t0, 0              # 1
        beqz t2, fail
        sltiu t2, t1, 2             # 1
        beqz t2, fail

# ---------------- 5: LUI / AUIPC ----------------
        li   gp, 5
        lui  t0, 0x12345
        li   t1, 0x12345000
        bne  t0, t1, fail
        jal  t1, auipc_here         # t1 = address of auipc_here
auipc_here:
        auipc t0, 0                 # t0 = PC of this instruction
        bne  t0, t1, fail

# ---------------- 6: loads/stores, byte/half/word + sign extension ----------------
        li   gp, 6
        li   s0, 0x100              # data buffer
        li   t0, 0x8899AABB
        sw   t0, 0(s0)
        lw   t1, 0(s0)              # load-use hazard next instruction
        bne  t1, t0, fail
        lb   t1, 0(s0)              # 0xBB -> sign extended
        li   t2, 0xFFFFFFBB
        bne  t1, t2, fail
        lbu  t1, 3(s0)              # 0x88
        li   t2, 0x88
        bne  t1, t2, fail
        lh   t1, 2(s0)              # 0x8899 -> sign extended
        li   t2, 0xFFFF8899
        bne  t1, t2, fail
        lhu  t1, 0(s0)              # 0xAABB
        li   t2, 0xAABB
        bne  t1, t2, fail
        li   t0, 0x55
        sb   t0, 1(s0)              # word becomes 0x889955BB
        li   t0, 0x1234
        sh   t0, 2(s0)              # word becomes 0x123455BB
        lw   t1, 0(s0)
        li   t2, 0x123455BB
        bne  t1, t2, fail

# ---------------- 7: load-use hazard into ALU and into store ----------------
        li   gp, 7
        li   t0, 41
        sw   t0, 4(s0)
        lw   t1, 4(s0)
        addi t1, t1, 1              # needs stall + MEM/WB forward
        sw   t1, 8(s0)              # store forwarded data
        lw   t2, 8(s0)
        li   t3, 42
        bne  t2, t3, fail

# ---------------- 8: all branch types (taken and not taken) ----------------
        li   gp, 8
        li   t0, -5
        li   t1, 3
        beq  t0, t1, fail
        bne  t0, t0, fail
        blt  t1, t0, fail
        bge  t0, t1, fail
        bltu t0, t1, fail           # unsigned: 0xFFFFFFFB > 3
        bgeu t1, t0, fail
        blt  t0, t1, b_ok1
        j    fail
b_ok1:  bge  t1, t0, b_ok2
        j    fail
b_ok2:  bltu t1, t0, b_ok3
        j    fail
b_ok3:  bgeu t0, t1, b_ok4
        j    fail
b_ok4:

# ---------------- 9: JAL / JALR function call (sum 1..10 via subroutine) -------
        li   gp, 9
        li   a0, 10
        call sum_n                  # a0 = 55
        li   t0, 55
        bne  a0, t0, fail

# ---------------- 10: Fibonacci(20) = 6765 ----------------
        li   gp, 10
        li   t0, 0                  # f(n-2)
        li   t1, 1                  # f(n-1)
        li   t2, 19                 # iterations
fib:    add  t3, t0, t1
        mv   t0, t1
        mv   t1, t3
        addi t2, t2, -1
        bnez t2, fib
        li   t4, 6765
        bne  t1, t4, fail

# ---------------- 11: software multiply 123*45 = 5535 (shift-add) ----------------
        li   gp, 11
        li   a0, 123
        li   a1, 45
        call mul_sw
        li   t0, 5535
        bne  a0, t0, fail

# ---------------- 12: bubble sort 8 words in memory, then verify ascending ----------
        li   gp, 12
        li   s0, 0x200
        li   t0, 9 ;  sw t0, 0(s0)
        li   t0, -3;  sw t0, 4(s0)
        li   t0, 77;  sw t0, 8(s0)
        li   t0, 0 ;  sw t0, 12(s0)
        li   t0, 12;  sw t0, 16(s0)
        li   t0, -50; sw t0, 20(s0)
        li   t0, 5 ;  sw t0, 24(s0)
        li   t0, 33;  sw t0, 28(s0)
        li   s1, 8                  # n
        li   t0, 0                  # i
outer:  li   t1, 0                  # j
        sub  t2, s1, t0
        addi t2, t2, -1             # limit = n-1-i
inner:  bge  t1, t2, next_i
        slli t3, t1, 2
        add  t3, t3, s0
        lw   t4, 0(t3)
        lw   t5, 4(t3)
        ble  t4, t5, noswap
        sw   t5, 0(t3)
        sw   t4, 4(t3)
noswap: addi t1, t1, 1
        j    inner
next_i: addi t0, t0, 1
        addi t6, s1, -1
        blt  t0, t6, outer
        # verify sorted ascending
        li   t0, 0
chk:    slli t3, t0, 2
        add  t3, t3, s0
        lw   t4, 0(t3)
        lw   t5, 4(t3)
        bgt  t4, t5, fail
        addi t0, t0, 1
        li   t6, 7
        blt  t0, t6, chk
        lw   t4, 0(s0)              # min must be -50
        li   t5, -50
        bne  t4, t5, fail
        lw   t4, 28(s0)             # max must be 77
        li   t5, 77
        bne  t4, t5, fail

# ---------------- 13: x0 is always zero ----------------
        li   gp, 13
        addi x0, x0, 99
        bnez x0, fail

# ================= PASS / FAIL =================
pass:   li   t0, 0x400
        li   t1, 1
        sw   t1, 0(t0)
p_loop: j    p_loop

fail:   li   t0, 0x400
        slli t1, gp, 1
        ori  t1, t1, 1
        sw   t1, 0(t0)
f_loop: j    f_loop

# ================= subroutines =================
# sum_n: a0 = 1 + 2 + ... + a0   (uses stack to exercise sw/lw of ra)
sum_n:  addi sp, sp, -4
        sw   ra, 0(sp)
        li   t0, 0
s_loop: add  t0, t0, a0
        addi a0, a0, -1
        bnez a0, s_loop
        mv   a0, t0
        lw   ra, 0(sp)
        addi sp, sp, 4
        ret

# mul_sw: a0 = a0 * a1 (unsigned shift-and-add)
mul_sw: li   t0, 0
m_loop: andi t1, a1, 1
        beqz t1, m_skip
        add  t0, t0, a0
m_skip: slli a0, a0, 1
        srli a1, a1, 1
        bnez a1, m_loop
        mv   a0, t0
        ret
