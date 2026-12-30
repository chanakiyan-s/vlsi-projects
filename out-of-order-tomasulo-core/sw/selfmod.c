/* writes a new instruction over an old one: works only because FENCE.I waits for the store */
#include <stdint.h>
int main_(void) {
#ifdef __riscv
    int x;
    __asm__ volatile("la t0, 1f\n li t1, 0x02A00513\n sw t1, 0(t0)\n fence.i\n .p2align 2\n1: addi a0, zero, 7\n mv %0, a0"
                     : "=r"(x) : : "t0", "t1", "a0", "memory");
    return x;
#else
    return 42;
#endif
}
