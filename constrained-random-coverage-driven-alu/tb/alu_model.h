// Reference model of the ALU. It works on whole numbers and copies nothing from the RTL:
// results come from exact 128-bit arithmetic, and flags from comparing the exact
// answer with the range that fits in W bits.
#ifndef ALU_MODEL_H
#define ALU_MODEL_H
#include <cstdint>

enum Op { ADD, ADC, SUB, SBC, CMP, SADD, SSUB, UADD, USUB, AND_, OR_, XOR_, ANDN,
          SLL, SRL, SRA, ROR, SLT, SLTU, MIN_, MAX_, MINU, MAXU, CLZ, POPC, ABS_, MUL, MULH, MULHU };

struct AluState { uint64_t acc = 0; bool n = 0, z = 0, c = 0, v = 0; };
struct AluOut   { uint64_t res; int flags; bool err, sat; };

static inline AluOut alu_step(AluState &s, int W, int op, uint64_t a, uint64_t b, bool use_acc) {
    typedef __int128 i128;
    typedef unsigned __int128 u128;
    const u128 two_w = (u128)1 << W;
    const uint64_t mask = (uint64_t)(two_w - 1);
    const i128 smax = ((i128)1 << (W - 1)) - 1, smin = -((i128)1 << (W - 1)), umax = (i128)mask;
    if (use_acc) a = s.acc;
    a &= mask; b &= mask;
    const i128 ua = a, ub = b;
    const i128 sa = ua > smax ? ua - (i128)two_w : ua;
    const i128 sb = ub > smax ? ub - (i128)two_w : ub;
    AluOut o{0, 0, false, false};
    i128 r = 0;                       // exact answer, cut to W bits at the end
    auto fits_s = [&](i128 t) { return t >= smin && t <= smax; };
    auto fits_u = [&](i128 t) { return t >= 0 && t <= umax; };

    switch (op) {
    case ADD: case ADC: {
        int k = (op == ADC) ? s.c : 0;
        r = ua + ub + k; s.c = !fits_u(r); s.v = !fits_s(sa + sb + k); break; }
    case SUB: case CMP: case SBC: {   // carry = 1 means "no borrow"
        int k = (op == SBC) ? !s.c : 0;
        r = ua - ub - k; s.c = fits_u(r); s.v = !fits_s(sa - sb - k); break; }
    case SADD: case SSUB:
        r = (op == SADD) ? sa + sb : sa - sb;
        o.sat = !fits_s(r); s.v = o.sat;
        if (r > smax) r = smax;
        if (r < smin) r = smin;
        break;
    case UADD: case USUB:
        r = (op == UADD) ? ua + ub : ua - ub;
        o.sat = !fits_u(r); s.v = o.sat;
        if (r > umax) r = umax;
        if (r < 0)    r = 0;
        break;
    case AND_: r = a & b;  break;
    case OR_:  r = a | b;  break;
    case XOR_: r = a ^ b;  break;
    case ANDN: r = a & ~b; break;
    case SLL: case SRL: case SRA: case ROR: {   // one bit at a time
        uint64_t t = a;
        for (int i = 0, n = b & 255; i < n; i++) {
            bool top = (t >> (W - 1)) & 1, low = t & 1;
            if (op == SLL) { s.c = top; t = (t << 1) & mask; }
            else {
                s.c = low; t >>= 1;
                if ((op == SRA && top) || (op == ROR && low)) t |= (uint64_t)1 << (W - 1);
            }
        }
        r = t; break; }
    case SLT:  r = sa < sb; break;
    case SLTU: r = ua < ub; break;
    case MIN_: r = sa < sb ? sa : sb; break;
    case MAX_: r = sa > sb ? sa : sb; break;
    case MINU: r = ua < ub ? ua : ub; break;
    case MAXU: r = ua > ub ? ua : ub; break;
    case CLZ:  { int n = W; for (uint64_t t = a; t; t >>= 1) n--; r = n; break; }
    case POPC: for (uint64_t t = a; t; t &= t - 1) r++; break;
    case ABS_: r = sa < 0 ? -sa : sa; s.v = !fits_s(r); break;
    case MUL:  r = sa * sb; s.v = !fits_s(r); break;
    case MULH: r = (sa * sb) >> W; break;
    case MULHU: r = (i128)(((u128)a * b) >> W); break;
    default:   o.err = true;
    }
    o.res = (uint64_t)r & mask;
    if (!o.err) {
        s.n = (o.res >> (W - 1)) & 1;
        s.z = o.res == 0;
        if (op != CMP) s.acc = o.res;
    }
    o.flags = s.n << 3 | s.z << 2 | s.c << 1 | (int)s.v;
    return o;
}
#endif
