# Recursive Fibonacci: fib(13) = 233. Calls and returns, deeper than the return stack.
        li   sp, 0x3F0
        li   a0, 13
        call fib
        sw   a0, 0x404(x0)
        li   t0, 1
        sw   t0, 0x400(x0)
end:    j    end
fib:    li   t0, 2
        blt  a0, t0, leaf
        addi sp, sp, -12
        sw   ra, 0(sp)
        sw   a0, 4(sp)
        addi a0, a0, -1
        call fib
        sw   a0, 8(sp)
        lw   a0, 4(sp)
        addi a0, a0, -2
        call fib
        lw   t1, 8(sp)
        add  a0, a0, t1
        lw   ra, 0(sp)
        addi sp, sp, 12
leaf:   ret
