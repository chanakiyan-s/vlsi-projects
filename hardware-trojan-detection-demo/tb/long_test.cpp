// Long random test at full speed (Verilator), as a verification team would run it.
// Compares every ciphertext and every latency with an independent C++ model.
// Usage: long_test <blocks>     prints one line: when the first difference was seen
#include "Vpresent80_infected.h"
#include "verilated.h"
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <random>
typedef unsigned __int128 u128;
static const uint8_t S[16] = {0xC,5,6,0xB,9,0,0xA,0xD,3,0xE,0xF,8,4,7,1,2};
static uint64_t SP[16][16];
static uint64_t enc(uint64_t s, u128 k) {
    const u128 M = (((u128)1) << 80) - 1;
    for (int r = 1; r <= 31; r++) {
        s ^= (uint64_t)(k >> 16);
        uint64_t t = 0; for (int i = 0; i < 16; i++) t |= SP[i][(s >> 4*i) & 15];
        s = t;
        k = ((k << 61) | (k >> 19)) & M;
        k = (k & ~((u128)15 << 76)) | ((u128)S[(int)(k >> 76)] << 76);
        k ^= (u128)r << 15;
    }
    return s ^ (uint64_t)(k >> 16);
}
double sc_time_stamp() { return 0; }
int main(int argc, char **argv) {
    long n = argc > 1 ? atol(argv[1]) : 1000;
    for (int i = 0; i < 16; i++) for (int v = 0; v < 16; v++) { SP[i][v] = 0;
        for (int b = 0; b < 4; b++) if (S[v] >> b & 1) { int p = 4*i + b; SP[i][v] |= 1ULL << (p == 63 ? 63 : 16*p % 63); } }
    if (enc(0, 0) != 0x5579C1387B228445ULL || enc(~0ULL, (((u128)1) << 80) - 1) != 0x3333DCD3213210D2ULL) { puts("C++ model wrong"); return 1; }
    Vpresent80_infected d; std::mt19937_64 rng(1);
    auto tick = [&]{ d.clk = 1; d.eval(); d.clk = 0; d.eval(); };
    d.clk = 0; d.rst_n = 0; d.in_valid = 0; d.out_ready = 1; d.eval(); tick(); d.rst_n = 1; d.eval();
    long late = 0, first_late = 0;
    for (long b = 1; b <= n; b++) {
        uint64_t p = rng(), kl = rng(); uint32_t kh = rng() & 0xFFFF;
        d.in_valid = 1; d.in_pt = p; d.in_key[0] = (uint32_t)kl; d.in_key[1] = kl >> 32; d.in_key[2] = kh; d.eval();
        if (!d.in_ready) { printf("block %ld: core not ready\n", b); return 0; }
        tick(); d.in_valid = 0; d.eval();
        int lat = 0; while (!d.out_valid && lat < 100) { tick(); lat++; }
        if (lat >= 100) { printf("block %ld: no answer (first %ld blocks all correct)\n", b, b - 1); return 0; }
        if (lat != 31) { late++; if (!first_late) first_late = b; }
        if (d.out_ct != enc(p, ((u128)kh << 64) | kl)) { printf("block %ld: wrong ciphertext\n", b); return 0; }
    }
    // the output is still valid in the clock in which the next block enters, so blocks run back to back
    if (late) printf("%ld blocks, all ciphertexts correct, %ld with a different latency, first in block %ld\n", n, late, first_late);
    else      printf("%ld blocks, no difference\n", n);
}
