// Drives the RTL (compiled by Verilator) and compares every result with
//   all  : this computer's own * / %, for EVERY operand pair (8-bit unit)
//   rand : the same, for N random operations (32 or 64 bits)
//   file : results recorded from a RISC-V emulator (tools/qemu_vectors.py)
#include "Vmuldiv_unit.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cstdint>
#include <random>
typedef __int128 i128; typedef unsigned __int128 u128;
static Vmuldiv_unit *t;
static uint64_t clocks = 0, ops = 0, bad = 0;
static const uint64_t MASK = WIDTH == 64 ? ~0ull : (1ull << WIDTH) - 1;

static void clk() { t->clk = 0; t->eval(); t->clk = 1; t->eval(); clocks++; }
static uint64_t run(int op, int w, uint64_t a, uint64_t b) {
    t->req_op = op; t->req_word = w; t->req_a = a & MASK; t->req_b = b & MASK; t->req_valid = 1; t->resp_ready = 1;
    t->eval(); if (!t->req_ready) { puts("ERROR not ready"); exit(1); }
    clk(); t->req_valid = 0; t->eval();
    int n = 0;
    while (!t->resp_valid) { clk(); if (++n > 300) { puts("ERROR no answer"); exit(1); } }
    return t->resp_data & MASK;                    // taken together with the next request
}
static int64_t sx(uint64_t v, int w) { return (int64_t)(v << (64 - w)) >> (64 - w); }
static uint64_t ref(int op, int w, uint64_t a, uint64_t b) {
    int W = w ? WIDTH / 2 : WIDTH;
    uint64_t m = W == 64 ? ~0ull : (1ull << W) - 1, ua = a & m, ub = b & m, r = 0;
    int64_t sa = sx(ua, W), sb = sx(ub, W);
    bool ovf = sb == -1 && sa == sx(1ull << (W - 1), W);
    switch (op) {
        case 0: r = ua * ub; break;
        case 1: r = (uint64_t)(((i128)sa * sb) >> W); break;
        case 2: r = (uint64_t)(((i128)sa * (i128)ub) >> W); break;
        case 3: r = (uint64_t)(((u128)ua * ub) >> W); break;
        case 4: r = !sb ? ~0ull : ovf ? (uint64_t)sa : (uint64_t)(sa / sb); break;
        case 5: r = !ub ? ~0ull : ua / ub; break;
        case 6: r = !sb ? (uint64_t)sa : ovf ? 0 : (uint64_t)(sa % sb); break;
        case 7: r = !ub ? ua : ua % ub; break;
    }
    return (w ? (uint64_t)sx(r, W) : r) & MASK;
}
static void check(int op, int w, uint64_t a, uint64_t b, uint64_t e) {
    uint64_t r = run(op, w, a, b); ops++;
    if (r != e && bad++ < 5) printf("ERROR op=%d w=%d a=%llx b=%llx: %llx, expected %llx\n", op, w,
        (unsigned long long)a, (unsigned long long)b, (unsigned long long)r, (unsigned long long)e);
}
int main(int argc, char **argv) {
    t = new Vmuldiv_unit; t->rst_n = 0; t->flush = 0; t->req_valid = 0; t->eval(); clk(); t->rst_n = 1; clk();
    const char *mode = argv[1];
    if (!strcmp(mode, "all")) {
        for (int w = 0; w <= WORDP; w++) for (int op = 0; op < 8; op++) {
            if (w && op >= 1 && op <= 3) continue;
            for (int a = 0; a < 256; a++) for (int b = 0; b < 256; b++) check(op, w, a, b, ref(op, w, a, b));
        }
    } else if (!strcmp(mode, "rand")) {
        std::mt19937_64 g(1); uint64_t a = 0, b = 0;
        for (long i = 0; i < atol(argv[2]); i++) {
            uint64_t s = g();
            if (s & 3) {                                         // else: same operands again
                a = g() >> ((s >> 8) % WIDTH);  b = g() >> ((s >> 16) % WIDTH);
                if (s & 4) a = -a; if (s & 8) b = -b;
                if (!((s >> 24) & 15)) a = b * (g() >> ((s >> 32) % WIDTH)) - ((s >> 4) & 1);
                if (!((s >> 40) & 63)) b = 0; if (!((s >> 46) & 63)) b = ~0ull;
                if (!((s >> 52) & 63)) a = 1ull << (WIDTH - 1);
            }
            int op = (s >> 60) & 7, w = WORDP && ((s >> 63) & 1) && (op == 0 || op >= 4);
            check(op, w, a, b, ref(op, w, a & MASK, b & MASK));
        }
    } else {
        FILE *f = fopen(argv[2], "r"); if (!f) { puts("ERROR no vector file"); return 1; }
        int op, w; unsigned long long a, b, e;
        while (fscanf(f, "%d %d %llx %llx %llx", &op, &w, &a, &b, &e) == 5) check(op, w, a, b, e);
        fclose(f);
    }
    printf("%10llu results compared, %llu wrong, %.2f clocks per operation\n",
           (unsigned long long)ops, (unsigned long long)bad, (double)clocks / ops);
    return bad || !ops;
}
