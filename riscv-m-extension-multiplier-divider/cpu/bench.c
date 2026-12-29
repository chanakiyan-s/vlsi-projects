// Small programs that multiply and divide. The same file is compiled twice: for RV32I, where
// the compiler calls software routines from libgcc, and for RV32IM.
// Every kernel stores a checksum at 0x3000, and time stamps at 0x3FF0.
#define RESULT ((volatile unsigned *)0x3000)
#define MARK   (*(volatile unsigned *)0x3FF0)
#define DONE   (*(volatile unsigned *)0x3FFC)
typedef unsigned u32; typedef long long s64;

static u32 seed = 12345;
static u32 rnd(void) { seed ^= seed << 13; seed ^= seed >> 17; seed ^= seed << 5; return seed; }

static int A[8][8], B[8][8], out[8][8];
__attribute__((noinline)) static u32 matmul(void) {              // MUL
    u32 s = 0;
    for (int i = 0; i < 8; i++) for (int j = 0; j < 8; j++) {
        int t = 0;
        for (int k = 0; k < 8; k++) t += A[i][k] * B[k][j];
        out[i][j] = t; s = s * 31 + t;
    }
    return s;
}
static u32 num[16];
__attribute__((noinline)) static u32 to_text(u32 base) {          // DIVU and REMU, same operands
    u32 s = 0;
    for (int i = 0; i < 16; i++) for (u32 v = num[i]; v; v /= base) s = (s << 3) + s + v % base;
    return s;
}
__attribute__((noinline)) static u32 gcd_sum(void) {              // REMU only
    u32 s = 0;
    for (int i = 0; i < 15; i++) { u32 a = num[i], b = num[i + 1]; while (b) { u32 t = a % b; a = b; b = t; } s += a * i; }
    return s;
}
static int coef[16], x[32];
__attribute__((noinline)) static u32 fir_q31(void) {              // MUL and MULH, same operands
    u32 s = 0;
    for (int i = 0; i < 16; i++) {
        s64 acc = 0;
        for (int k = 0; k < 16; k++) acc += (s64)coef[k] * x[i + 15 - k];
        s = s * 31 + (u32)(acc >> 31);
    }
    return s;
}
int main(void) {
    volatile u32 ten = 10;
    for (int i = 0; i < 8; i++) for (int j = 0; j < 8; j++) { A[i][j] = (int)rnd() >> 20; B[i][j] = (int)rnd() >> 20; }
    for (int i = 0; i < 16; i++) { num[i] = rnd() >> (i & 7); coef[i] = (int)rnd() >> 4; }
    for (int i = 0; i < 32; i++) x[i] = (int)rnd();
    MARK = 0; RESULT[0] = matmul();      MARK = 1;
    MARK = 0; RESULT[1] = to_text(ten);  MARK = 2;
    MARK = 0; RESULT[2] = gcd_sum();     MARK = 3;
    MARK = 0; RESULT[3] = fir_q31();     MARK = 4;
    DONE = 1;
    for (;;) ;
}
