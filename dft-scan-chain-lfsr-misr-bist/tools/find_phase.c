// Offline helper for rtl/phase_shifter.v. For every XOR of three stages of the
// 24-bit LFSR it prints how many clocks its bit stream is away from the stream
// of stage 0, and the mask.
//   gcc -O2 tools/find_phase.c -o build/find_phase && build/find_phase | sort -n
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

enum { W = 24 };
static const uint32_t MASK = (1u << W) - 1, TAPS = 0xE10000;   // reversed x^7+x^2+x+1

static uint32_t next(uint32_t s) { return ((s << 1) | __builtin_parity(s & TAPS)) & MASK; }

// 24 successive output bits of a mask, starting from state 1. They identify
// the position in the m-sequence.
static uint32_t window(uint32_t mask) {
    uint32_t s = 1, v = 0;
    for (int k = 0; k < W; k++) { v = (v << 1) | __builtin_parity(s & mask); s = next(s); }
    return v;
}

int main(void) {
    uint32_t *pos = malloc(sizeof(uint32_t) << W), s = 1;
    for (uint32_t k = 0; k < MASK; k++) { pos[s] = k; s = next(s); }
    if (s != 1) return 1;                                       // not maximal length
    uint32_t ref = pos[window(1)];
    for (int a = 0; a < W; a++)
        for (int b = a + 1; b < W; b++)
            for (int c = b + 1; c < W; c++) {
                uint32_t m = 1u << a | 1u << b | 1u << c;
                printf("%u %06x\n", (pos[window(m)] + MASK - ref) % MASK, m);
            }
    free(pos);
    return 0;
}
