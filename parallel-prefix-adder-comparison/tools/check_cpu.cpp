// Compares one 64-bit adder (compiled by Verilator) with this computer's own adder.
// Usage: make cpu
#include "Vprefix_adder.h"
#include "verilated.h"
#include <cstdint>
#include <cstdio>
#include <cstdlib>
typedef unsigned __int128 u128;
typedef __int128 s128;
static uint64_t st = 0x9E3779B97F4A7C15ull;
static uint64_t rnd() { st ^= st << 13; st ^= st >> 7; st ^= st << 17; return st * 0x2545F4914F6CDD1Dull; }

static Vprefix_adder *d;
static bool ok(uint64_t a, uint64_t b, int cin, int sub) {
    d->a = a; d->b = b; d->cin = cin; d->sub = sub; d->eval();
    u128 u = sub ? (u128)a - b - !cin : (u128)a + b + cin;
    s128 s = sub ? (s128)(int64_t)a - (int64_t)b - !cin : (s128)(int64_t)a + (int64_t)b + cin;
    uint64_t r = (uint64_t)u;
    int c = sub ? !((u >> 64) & 1) : (int)((u >> 64) & 1);
    return d->sum == r && d->cout == c && d->ovf == (s != (int64_t)s) && d->zero == (r == 0);
}
// Directed: a carry born at bit i passes every bit up to j. Returns tests until the first error
static long chains() {
    long n = 0;
    for (int i = -1; i < 64; i++) for (int j = i + 1; j <= 64; j++) {
        uint64_t pass = 0; for (int k = i + 1; k < j; k++) pass |= 1ull << k;
        uint64_t born = i < 0 ? 0 : 1ull << i, r = rnd();
        n++; if (!ok((r & pass) | born, (~r & pass) | born, i < 0, 0)) return n;
    }
    return -n;
}
int main(int argc, char **argv) {
    long n = argc > 1 ? atol(argv[1]) : 1000000, bad = 0;
    bool hunt = argc > 2;       // look for the first error instead of counting
    d = new Vprefix_adder; d->clk = 0; d->rst_n = 1; d->in_valid = 1;
    long c = chains();
    if (hunt) {                 // plain random numbers only
        long i = 0; for (; i < n; i++) if (!ok(rnd(), rnd(), rnd() >> 63, 0)) break;
        printf("random: %s after %ld additions | carry chains: %s after %ld additions\n",
               i < n ? "FOUND" : "missed", i < n ? i + 1 : n, c > 0 ? "FOUND" : "missed", labs(c));
        return 0;
    }
    bad = c > 0;
    for (long i = 0; i < n; i++) {
        uint64_t a = rnd(), b = rnd(), k = rnd(), m = k >> 58;
        switch ((k >> 8) & 3) {
            case 0: b = ~a ^ (1ull << m); break;
            case 1: b = ~a ^ (rnd() & rnd() & rnd()); break;
            case 2: a >>= m; b >>= rnd() >> 58; break;
        }
        if (!ok(a, b, k & 1, (k >> 1) & 1) && bad++ < 3) printf("ERROR a=%llx b=%llx\n", (unsigned long long)a, (unsigned long long)b);
    }
    printf("W=64 ARCH=%d: %ld carry chains and %ld random a+b and a-b, %ld errors\n", ARCHP, labs(c), n, bad);
    return bad != 0;
}
