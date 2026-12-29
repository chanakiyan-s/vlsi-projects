# Collatz: total number of steps to reach 1 from every start value 1..60.
        li   s0, 1
        li   s1, 60
        li   s2, 0
        li   t5, 1
start:  mv   t0, s0
step:   beq  t0, t5, done
        addi s2, s2, 1
        andi t1, t0, 1
        beqz t1, even
        slli t1, t0, 1          # 3n + 1
        add  t0, t0, t1
        addi t0, t0, 1
        j    step
even:   srli t0, t0, 1
        j    step
done:   addi s0, s0, 1
        ble  s0, s1, start
        sw   s2, 0x404(x0)
        sw   t5, 0x400(x0)
end:    j    end
