# Sieve of Eratosthenes: 97 primes below 512. One byte per number from 0x800.
        li   s0, 0x800
        li   s1, 512
        li   s2, 0              # count
        li   t0, 2
outer:  add  t1, s0, t0
        lbu  t2, 0(t1)
        bnez t2, next           # already crossed out
        addi s2, s2, 1
        add  t3, t0, t0
        bge  t3, s1, next
        li   t5, 1
inner:  add  t4, s0, t3
        sb   t5, 0(t4)
        add  t3, t3, t0
        blt  t3, s1, inner
next:   addi t0, t0, 1
        blt  t0, s1, outer
        sw   s2, 0x404(x0)
        li   t0, 1
        sw   t0, 0x400(x0)
end:    j    end
