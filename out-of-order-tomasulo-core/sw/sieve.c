/* prime numbers below 2000: many stores, predictable branches */
#include <stdint.h>
static uint8_t f[2000];
int main_(void) {
    int c = 0;
    for (int i = 0; i < 2000; i++) f[i] = 1;
    for (int i = 2; i < 2000; i++) if (f[i]) { c++; for (int j = i + i; j < 2000; j += i) f[j] = 0; }
    return c;            /* 303 */
}
