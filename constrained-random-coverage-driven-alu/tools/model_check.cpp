// Is the reference model itself right? Compare it with the flags and results of the
// real x86-64 processor that runs this program (32-bit and 64-bit operands).
#include "../tb/alu_model.h"
#include <cstdio>
#include <cstdlib>
#include <algorithm>
#if !defined(__x86_64__)
int main() { puts("model check skipped: this check needs an x86-64 processor"); }
#else
static uint64_t rs = 88172645463325252ull;
static uint64_t rnd() { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs * 2685821657736338717ull; }
struct R { uint64_t r; int c, v, n, z; };
#define FL "setc %b1; seto %b2; sets %b3; setz %b4"
#define OUTS "+r"(r), "=&q"(c), "=&q"(v), "=&q"(n), "=&q"(z)
#define PACK R{(uint64_t)r, c, v, n, z}
template <class T> R x_add(T a, T b)        { T r=a; char c,v,n,z; asm("add %5,%0;" FL : OUTS : "r"(b) : "cc"); return PACK; }
template <class T> R x_sub(T a, T b)        { T r=a; char c,v,n,z; asm("sub %5,%0;" FL : OUTS : "r"(b) : "cc"); return PACK; }
template <class T> R x_adc(T a, T b, char k){ T r=a; char c,v,n,z; asm("addb $-1,%b6; adc %5,%0;" FL : OUTS : "r"(b), "q"(k) : "cc"); return PACK; }
template <class T> R x_sbb(T a, T b, char k){ T r=a; char c,v,n,z; asm("addb $-1,%b6; sbb %5,%0;" FL : OUTS : "r"(b), "q"(k) : "cc"); return PACK; }
template <class T> R x_neg(T a)             { T r=a; char c,v,n,z; asm("neg %0;" FL : OUTS : : "cc"); return PACK; }
template <class T> R x_imul(T a, T b)       { T r=a; char c,v,n,z; asm("imul %5,%0;" FL : OUTS : "r"(b) : "cc"); return PACK; }
template <class T> R x_shl(T a, char k)     { T r=a; char c,v,n,z; asm("shl %%cl,%0;" FL : OUTS : "c"(k) : "cc"); return PACK; }
template <class T> R x_shr(T a, char k)     { T r=a; char c,v,n,z; asm("shr %%cl,%0;" FL : OUTS : "c"(k) : "cc"); return PACK; }
template <class T> R x_sar(T a, char k)     { T r=a; char c,v,n,z; asm("sar %%cl,%0;" FL : OUTS : "c"(k) : "cc"); return PACK; }
template <class T> R x_ror(T a, char k)     { T r=a; char c,v,n,z; asm("ror %%cl,%0;" FL : OUTS : "c"(k) : "cc"); return PACK; }

static long checks = 0;
static void want(bool ok, int W, int op, uint64_t a, uint64_t b, const char *what) {
    checks++;
    if (!ok) { printf("MODEL MISMATCH W=%d op=%d a=%llx b=%llx: %s\n", W, op,
                      (unsigned long long)a, (unsigned long long)b, what); exit(1); }
}

template <class T, class S, class D, class UD> void run(long count) {
    const int W = 8 * sizeof(T);
    for (long i = 0; i < count; i++) {
        uint64_t pick[8] = {0, 1, (T)~(T)0, (T)((T)1 << (W-1)), (T)(((T)1 << (W-1)) - 1), rnd(), rnd(), rnd() >> (rnd() & 63)};
        T a = (T)pick[rnd() & 7], b = (T)pick[rnd() & 7];
        if (rnd() % 8 == 0) b = a;
        if (rnd() % 8 == 0) b = ~a;
        for (int op = 0; op <= MULHU; op++) {
            AluState s; s.c = rnd() & 1; s.v = rnd() & 1;
            bool c0 = s.c, v0 = s.v;
            AluOut o = alu_step(s, W, op, a, b, false);
            S sa = (S)a, sb = (S)b, sr;
            int k = b & 255, k1 = 1 + k % (W - 1);
            auto same = [&](R h, bool borrow) {        // x86 carry after a subtraction is "borrow"
                want((T)h.r == (T)o.res, W, op, a, b, "result");
                want(h.c == (borrow ? !s.c : s.c) && h.v == s.v && h.n == s.n && h.z == s.z, W, op, a, b, "flags"); };
            auto val = [&](T e) { want(e == (T)o.res, W, op, a, b, "result"); };
            switch (op) {
            case ADD: same(x_add<T>(a, b), 0); break;
            case ADC: same(x_adc<T>(a, b, c0), 0); break;
            case SUB: case CMP: same(x_sub<T>(a, b), 1); break;
            case SBC: same(x_sbb<T>(a, b, !c0), 1); break;
            case SADD: { bool v = __builtin_add_overflow(sa, sb, &sr); val(v ? (sa < 0 ? (T)1 << (W-1) : (T)~((T)1 << (W-1))) : (T)sr); want(v == o.sat && v == s.v, W, op, a, b, "sat"); break; }
            case SSUB: { bool v = __builtin_sub_overflow(sa, sb, &sr); val(v ? (sa < 0 ? (T)1 << (W-1) : (T)~((T)1 << (W-1))) : (T)sr); want(v == o.sat && v == s.v, W, op, a, b, "sat"); break; }
            case UADD: { R h = x_add<T>(a, b); val(h.c ? (T)~(T)0 : (T)h.r); want(h.c == o.sat, W, op, a, b, "sat"); break; }
            case USUB: { R h = x_sub<T>(a, b); val(h.c ? 0 : (T)h.r); want(h.c == o.sat, W, op, a, b, "sat"); break; }
            case AND_: val(a & b); break;   case OR_:  val(a | b); break;
            case XOR_: val(a ^ b); break;   case ANDN: val(a & ~b); break;
            // the processor uses the amount modulo W, so compare amounts 1 to W-1 here
            case SLL: case SRL: case SRA: case ROR: {
                AluState t; AluOut p = alu_step(t, W, op, a, k1, false);
                R h = op == SLL ? x_shl<T>(a, k1) : op == SRL ? x_shr<T>(a, k1) : op == SRA ? x_sar<T>(a, k1) : x_ror<T>(a, k1);
                want((T)h.r == (T)p.res && h.c == t.c, W, op, a, k1, "shift"); break; }
            case SLT:  val(sa < sb); break;  case SLTU: val(a < b); break;
            case MIN_: val((T)std::min(sa, sb)); break;  case MAX_: val((T)std::max(sa, sb)); break;
            case MINU: val(std::min(a, b)); break;       case MAXU: val(std::max(a, b)); break;
            case CLZ:  val(a ? (T)(__builtin_clzll(a) - (64 - W)) : (T)W); break;
            case POPC: val((T)__builtin_popcountll(a)); break;
            case ABS_: { R h = x_neg<T>(a); val(sa < 0 ? (T)h.r : a); want(s.v == (sa < 0 && h.v), W, op, a, b, "V"); break; }
            case MUL:  { R h = x_imul<T>(a, b); val((T)h.r); want(h.v == s.v, W, op, a, b, "V"); break; }
            case MULH: val((T)(((D)sa * sb) >> W)); break;
            case MULHU: val((T)(((UD)a * b) >> W)); break;
            }
            if (op >= AND_ && op <= ANDN) want(s.c == c0 && s.v == v0, W, op, a, b, "C and V must not change");
        }
    }
}
int main(int argc, char **argv) {
    long n = argc > 1 ? atol(argv[1]) : 1000000;
    run<uint32_t, int32_t, int64_t, uint64_t>(n);
    run<uint64_t, int64_t, __int128, unsigned __int128>(n);
    printf("reference model against the x86-64 processor: %ld operations, %ld checks, 0 mismatches\n", 2 * n * 29, checks);
}
#endif
