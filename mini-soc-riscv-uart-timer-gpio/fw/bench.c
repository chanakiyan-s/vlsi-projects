// Small benchmark. The results are compared with the same functions compiled for the PC
// (make host), the clocks and instructions are measured with mcycle and minstret.
#ifndef HOST
#include "soc.h"
#else
#include <stdint.h>
#include <stdio.h>
#endif

static uint32_t rng = 1;
static uint32_t rnd(void) { rng ^= rng << 13; rng ^= rng >> 17; rng ^= rng << 5; return rng; }

static uint32_t v[128];
static uint32_t sort(void)                          // insertion sort: loads, stores, branches
{
    for (int i = 0; i < 128; i++) v[i] = rnd();
    for (int i = 1; i < 128; i++) {
        uint32_t x = v[i]; int j = i;
        for (; j > 0 && v[j - 1] > x; j--) v[j] = v[j - 1];
        v[j] = x;
    }
    uint32_t h = 0;
    for (int i = 0; i < 128; i++) h = h * 31 + v[i];
    return h;
}
static uint32_t crc(void)                           // CRC-32 bit by bit: ALU and branches
{
    uint32_t c = ~0u;
    const uint8_t *p = (const uint8_t *)v;
    for (int i = 0; i < 512; i++) {
        c ^= p[i];
        for (int k = 0; k < 8; k++) c = (c & 1) ? (c >> 1) ^ 0xEDB88320 : c >> 1;
    }
    return ~c;
}
static uint32_t matmul(void)                        // multiply in software (no M extension)
{
    static int16_t a[8][8], b[8][8]; uint32_t h = 0;
    for (int i = 0; i < 64; i++) { a[i / 8][i % 8] = (int16_t)rnd(); b[i / 8][i % 8] = (int16_t)rnd(); }
    for (int i = 0; i < 8; i++) for (int j = 0; j < 8; j++) {
        int32_t s = 0;
        for (int k = 0; k < 8; k++) s += a[i][k] * b[k][j];
        h = (h << 5) ^ (h >> 27) ^ (uint32_t)s;
    }
    return h;
}
static uint32_t strings(void)                       // byte loads and stores
{
    static char s[256], t[256]; uint32_t n = 0;
    for (int r = 0; r < 8; r++) {
        int l = 100 + (int)(rnd() & 127);
        for (int i = 0; i < l; i++) s[i] = (char)('a' + (rnd() & 15));
        s[l] = 0;
        char *d = t; const char *q = s; while ((*d++ = *q++)) ;
        for (q = t; *q; q++) if (*q == 'e') n++;
        n = n * 7 + (uint32_t)(q - t);
    }
    return n;
}
static uint32_t collatz(void)                       // short loops with hard branches
{
    uint32_t best = 0, arg = 0;
    for (uint32_t i = 1; i < 200; i++) {
        uint32_t n = i, c = 0;
        while (n != 1) { n = (n & 1) ? n + (n << 1) + 1 : n >> 1; c++; }
        if (c > best) { best = c; arg = i; }
    }
    return (arg << 16) | best;
}

static uint32_t (*const f[5])(void) = { sort, crc, matmul, strings, collatz };
#ifdef HOST
int main(void) { for (int i = 0; i < 5; i++) printf("%08x\n", f[i]()); return 0; }
#else
int main(void)
{
    for (int i = 0; i < 5; i++) {
        uint32_t c = csr_read(mcycle), n = csr_read(minstret);
        uint32_t r = f[i]();
        n = csr_read(minstret) - n; c = csr_read(mcycle) - c;
        puthex(r, 8); putch(' '); puthex(c, 8); putch(' '); puthex(n, 8); putch('\n');
    }
    putch('$');
    for (;;) ;
}
#endif
