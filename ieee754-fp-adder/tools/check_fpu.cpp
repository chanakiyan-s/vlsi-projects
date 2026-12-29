// Compares the Verilog adder (compiled by Verilator) with the floating-point unit
// of this computer: result and exception flags, in the 4 rounding modes x86 has.
// Usage: make fpu    (builds it for float32 and float64, single and dual path)
#include "Vfp_adder.h"
#include "verilated.h"
#include <cfenv>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#ifdef F64
typedef double real_t;  typedef uint64_t bits_t;
static const int EW = 11, FW = 52;  static const bits_t QNAN = 0x7FF8000000000000ull;
#else
typedef float real_t;   typedef uint32_t bits_t;
static const int EW = 8, FW = 23;   static const bits_t QNAN = 0x7FC00000u;
#endif
static const int EMAX = (1 << EW) - 1;
static const bits_t FM = ((bits_t)1 << FW) - 1;

static uint64_t st = 0x9E3779B97F4A7C15ull;
static uint64_t rnd() { st ^= st << 13; st ^= st >> 7; st ^= st << 17; return st * 0x2545F4914F6CDD1Dull; }
static int range(int lo, int hi) { return lo + (int)((rnd() >> 20) % (uint64_t)(hi - lo + 1)); }
static bits_t frac() {
    switch (range(0, 7)) {
        case 0: return 0;
        case 1: return FM;
        case 2: return (bits_t)1 << range(0, FW - 1);
        case 3: return FM >> range(0, FW - 1);
        case 4: return FM & (FM << range(0, FW - 1));
        default: return (bits_t)rnd() & FM;
    }
}
struct Op { bits_t a, b, r; int sub, rm, f; };

static Op make() {
    Op o; int ea = range(0, 9) == 0 ? range(0, 2) : range(0, EMAX), eb;
    eb = range(0, 3) == 0 ? range(0, EMAX) : range(0, 2) ? ea + range(-FW - 4, FW + 4) : ea + range(-2, 2);
    if (eb < 0) eb = 0;
    if (eb > EMAX) eb = EMAX;
    o.a = ((bits_t)(rnd() & 1) << (EW + FW)) | ((bits_t)ea << FW) | frac();
    o.b = ((bits_t)(rnd() & 1) << (EW + FW)) | ((bits_t)eb << FW) | frac();
    if (range(0, 15) == 0) o.b = o.a ^ (bits_t)range(0, 7);
    o.sub = rnd() & 1; o.rm = range(0, 3);

    static const int mode[4] = {FE_TONEAREST, FE_TOWARDZERO, FE_DOWNWARD, FE_UPWARD};
    volatile real_t x, y, z; bits_t r;
    memcpy((void *)&x, &o.a, sizeof r); memcpy((void *)&y, &o.b, sizeof r);
    fesetround(mode[o.rm]); feclearexcept(FE_ALL_EXCEPT);
    if (o.sub) z = x - y; else z = x + y;
    int e = fetestexcept(FE_ALL_EXCEPT);
    fesetround(FE_TONEAREST);
    memcpy(&r, (void *)&z, sizeof r);
    // x86 passes on the bits of an input NaN. The RTL, like RISC-V, gives one fixed NaN
    if ((r & ~((bits_t)1 << (EW + FW))) > ((bits_t)EMAX << FW)) r = QNAN;
    o.r = r;
    o.f = (e & FE_INVALID ? 16 : 0) | (e & FE_DIVBYZERO ? 8 : 0) | (e & FE_OVERFLOW ? 4 : 0) |
          (e & FE_UNDERFLOW ? 2 : 0) | (e & FE_INEXACT ? 1 : 0);
    return o;
}

int main(int argc, char **argv) {
    long n = argc > 1 ? atol(argv[1]) : 1000000, ok = 0, bad = 0, flag[5] = {0};
    Vfp_adder d;
    Op q[8]; int head = 0, tail = 0;
    d.clk = 0; d.rst_n = 0; d.in_valid = 0; d.out_ready = 1; d.eval(); d.rst_n = 1; d.eval();
    for (long i = 0; ok + bad < n; i++) {
        Op o = make();
        d.a = o.a; d.b = o.b; d.sub = o.sub; d.rm = o.rm; d.in_valid = 1;
        q[head++ & 7] = o;
        d.clk = 1; d.eval(); d.clk = 0; d.eval();
        if (d.out_valid) {
            Op &e = q[tail++ & 7];
            for (int k = 0; k < 5; k++) flag[k] += e.f >> k & 1;
            if ((bits_t)d.result == e.r && d.flags == e.f) ok++;
            else if (bad++ < 5) printf("  MISMATCH %llx %c %llx rm=%d: RTL %llx %02x, FPU %llx %02x\n",
                (unsigned long long)e.a, e.sub ? '-' : '+', (unsigned long long)e.b, e.rm,
                (unsigned long long)d.result, d.flags, (unsigned long long)e.r, e.f);
        } else if (i > 10) { printf("  no output\n"); return 1; }
    }
    printf("float%d: %ld operations equal to the FPU, %ld different | FPU flags: %ld invalid, %ld overflow, %ld underflow, %ld inexact\n",
           1 + EW + FW, ok, bad, flag[4], flag[2], flag[1], flag[0]);
    return bad != 0;
}
