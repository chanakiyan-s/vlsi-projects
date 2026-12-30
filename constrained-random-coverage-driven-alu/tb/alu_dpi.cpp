// DPI-C bridge: lets the SystemVerilog testbench call the C++ reference model.
#include "alu_model.h"
#include <cstring>

static AluState st;

extern "C" void model_reset() { st = AluState(); }

// Runs one operation and changes the model state. a_eff is operand a after the
// accumulator choice; c_in is the carry before the operation.
extern "C" void model_step(int W, int op, long long a, long long b, int use_acc,
                           long long *res, int *flags, int *err, int *sat,
                           long long *a_eff, int *c_in) {
    uint64_t mask = W == 64 ? ~0ull : (1ull << W) - 1;
    *a_eff = (long long)((use_acc ? st.acc : (uint64_t)a) & mask);
    *c_in = st.c;
    AluOut o = alu_step(st, W, op, (uint64_t)a, (uint64_t)b, use_acc);
    *res = (long long)o.res; *flags = o.flags; *err = o.err; *sat = o.sat;
}

// Which {N,Z,C,V} values can follow each operation? Answered by trying every operand
// pair and every earlier C and V at W = 8. Bit f of the result: flags value f is possible.
extern "C" int model_reach(int op) {
    static int table[32];
    static bool done = false;
    if (!done) {
        std::memset(table, 0, sizeof table);
        for (int o = 0; o < 32; o++)
            for (int a = 0; a < 256; a++) for (int b = 0; b < 256; b++) for (int cv = 0; cv < 4; cv++) {
                AluState s; s.c = cv >> 1; s.v = cv & 1;
                // N and Z before the operation matter only to illegal ones: 00, 01 or 10
                s.n = a % 3 == 1; s.z = a % 3 == 2;
                table[o] |= 1 << alu_step(s, 8, o, a, b, false).flags;
            }
        done = true;
    }
    return table[op];
}
