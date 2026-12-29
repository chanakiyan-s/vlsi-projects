# Bubble sort of 40 pseudo-random words, then the number of ordered pairs: 39.
# The "swap or not" branch depends on random data and is hard to predict.
        li   s0, 0x800
        li   s1, 40
        li   t0, 0
        li   t1, 12345
fill:   slli t2, t1, 13         # xorshift generator
        xor  t1, t1, t2
        srli t2, t1, 17
        xor  t1, t1, t2
        slli t2, t1, 5
        xor  t1, t1, t2
        slli t3, t0, 2
        add  t3, t3, s0
        sw   t1, 0(t3)
        addi t0, t0, 1
        blt  t0, s1, fill
        addi s2, s1, -1         # pairs in this pass
pass:   mv   t3, s0
        li   t0, 0
pair:   lw   t4, 0(t3)
        lw   t5, 4(t3)
        ble  t4, t5, keep
        sw   t5, 0(t3)
        sw   t4, 4(t3)
keep:   addi t3, t3, 4
        addi t0, t0, 1
        blt  t0, s2, pair
        addi s2, s2, -1
        bgtz s2, pass
        li   s3, 0              # check
        li   t0, 1
        mv   t3, s0
chk:    lw   t4, 0(t3)
        lw   t5, 4(t3)
        bgt  t4, t5, skip
        addi s3, s3, 1
skip:   addi t3, t3, 4
        addi t0, t0, 1
        blt  t0, s1, chk
        sw   s3, 0x404(x0)
        li   t0, 1
        sw   t0, 0x400(x0)
end:    j    end
