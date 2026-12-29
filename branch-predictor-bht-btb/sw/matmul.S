# 6x6 matrix product C = A*B with A[i][j] = i+j and B[i][j] = i*2+j, multiply by a
# function (shift and add). Result: the sum of all elements of C, 6300.
        li   sp, 0x3F0
        li   s0, 0              # i
        li   s7, 0              # sum
        li   s6, 6
li_i:   li   s1, 0              # j
li_j:   li   s2, 0              # k
li_k:   add  a0, s0, s2         # A[i][k]
        slli a1, s2, 1
        add  a1, a1, s1         # B[k][j]
        call mul
        add  s7, s7, a0
        addi s2, s2, 1
        blt  s2, s6, li_k
        addi s1, s1, 1
        blt  s1, s6, li_j
        addi s0, s0, 1
        blt  s0, s6, li_i
        sw   s7, 0x404(x0)
        li   t0, 1
        sw   t0, 0x400(x0)
end:    j    end
mul:    li   t0, 0
m1:     andi t1, a1, 1
        beqz t1, m2
        add  t0, t0, a0
m2:     slli a0, a0, 1
        srli a1, a1, 1
        bnez a1, m1
        mv   a0, t0
        ret
