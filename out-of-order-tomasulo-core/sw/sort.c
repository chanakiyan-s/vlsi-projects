/* quicksort of random numbers: branches that cannot be predicted */
#include <stdint.h>
#define N 300
static int32_t v[N];
static void qs(int32_t *a, int lo, int hi) {
    while (lo < hi) {
        int32_t p = a[(lo + hi) >> 1]; int i = lo, j = hi;
        while (i <= j) {
            while (a[i] < p) i++;
            while (a[j] > p) j--;
            if (i <= j) { int32_t t = a[i]; a[i] = a[j]; a[j] = t; i++; j--; }
        }
        if (j - lo < hi - i) { qs(a, lo, j); lo = i; } else { qs(a, i, hi); hi = j; }
    }
}
int main_(void) {
    uint32_t r = 12345;
    for (int i = 0; i < N; i++) { r ^= r << 13; r ^= r >> 17; r ^= r << 5; v[i] = (int32_t)r; }
    qs(v, 0, N - 1);
    uint32_t h = 0;
    for (int i = 0; i < N; i++) { h = h * 31 + (uint32_t)v[i]; if (i && v[i - 1] > v[i]) return 0; }
    return (int)h;
}
