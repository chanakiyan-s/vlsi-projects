// Compares the Verilog multiplier (compiled by Verilator) with the multiplier of this
// computer. Usage: make cpu    (32-bit and 64-bit, Booth + Wallace and AND + Dadda)
#include "Vbooth_wallace_mult.h"
#include "verilated.h"
#include <cstdint>
#include <cstdio>
#include <cstdlib>
typedef unsigned __int128 u128;
typedef __int128 s128;

static uint64_t st = 0x9E3779B97F4A7C15ull;
static uint64_t rnd() { st ^= st << 13; st ^= st >> 7; st ^= st << 17; return st * 0x2545F4914F6CDD1Dull; }
static uint64_t operand() {
    uint64_t x = rnd(), k = rnd() >> 58;
    switch (rnd() >> 61) {
        case 0: return ~0ull << k;
        case 1: return ~0ull >> k;
        case 2: return x & rnd() & rnd();
        default: return x;
    }
}
#if WIDTH == 64
static void put(VlWide<4> &w, u128 v) { for (int i = 0; i < 4; i++) w[i] = (uint32_t)(v >> (32 * i)); }
static u128 get(const VlWide<4> &w) { u128 v = 0; for (int i = 3; i >= 0; i--) v = (v << 32) | w[i]; return v; }
static s128 sx(uint64_t v) { return (int64_t)v; }
#else
static void put(QData &w, u128 v) { w = (uint64_t)v; }
static u128 get(const QData &w) { return w; }
static s128 sx(uint64_t v) { return (int32_t)v; }
#endif

int main(int argc, char **argv) {
    long n = argc > 1 ? atol(argv[1]) : 1000000, bad = 0;
    Vbooth_wallace_mult *d = new Vbooth_wallace_mult;
    d->rst_n = 1; d->en = 1; d->in_valid = 1;
    const u128 mask = WIDTH == 64 ? ~(u128)0 : (u128)~0ull;
    for (long i = 0; i < n; i++) {
        uint64_t a = operand(), b = operand(), s = rnd() >> 62;
        if (WIDTH == 32) { a = (uint32_t)(a >> (rnd() >> 59)); b = (uint32_t)(b >> (rnd() >> 59)); }
        u128 c = ((u128)rnd() << 64) | rnd();
        d->a = a; d->b = b; d->a_signed = s & 1; d->b_signed = s >> 1; put(d->c, c);
        d->eval();
        u128 x = (s & 1) ? (u128)sx(a) : (u128)a, y = (s >> 1) ? (u128)sx(b) : (u128)b;
        if (get(d->p) != ((x * y + c) & mask) && bad++ < 3)
            printf("ERROR a=%llx b=%llx signs=%d\n", (unsigned long long)a, (unsigned long long)b, (int)s);
    }
    printf("W=%d BOOTH=%d TREE=%d: %ld random a*b+c, %ld errors\n", WIDTH, BOOTHP, TREEP, n, bad);
    delete d;
    return bad != 0;
}
