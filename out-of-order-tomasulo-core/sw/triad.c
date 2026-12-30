/* a[i] = b[i] + 3 * c[i]: independent loads, memory latency hides behind each other */
#include <stdint.h>
#define N 400
static uint32_t a[N], b[N], c[N];
int main_(void) {
    for (uint32_t i = 0; i < N; i++) { b[i] = i * i; c[i] = i ^ 0x55; }
    for (int r = 0; r < 3; r++) for (int i = 0; i < N; i++) a[i] = b[i] + 3 * c[i];
    uint32_t h = 0;
    for (int i = 0; i < N; i++) h = h * 31 + a[i];
    return (int)h;
}
