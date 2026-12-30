/* 12 x 12 matrix product: independent multiplications, regular loads */
#include <stdint.h>
#define N 12
static int32_t a[N][N], b[N][N], c[N][N];
int main_(void) {
    for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) { a[i][j] = i * 7 - j * 3; b[i][j] = i * j + 5; }
    for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) {
        int32_t s = 0;
        for (int k = 0; k < N; k++) s += a[i][k] * b[k][j];
        c[i][j] = s;
    }
    uint32_t h = 0;
    for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) h = h * 31 + (uint32_t)c[i][j];
    return (int)h;
}
