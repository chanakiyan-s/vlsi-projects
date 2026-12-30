/* scale values with divisions, while an independent sum runs beside them */
#include <stdint.h>
int main_(void) {
    uint32_t h = 0, s = 1, r = 99991;
    for (uint32_t i = 1; i < 200; i++) {
        uint32_t q = r / (i + 3);
        for (int k = 0; k < 5; k++) { s = s * 5 + i; s ^= s >> 9; }
        h = h * 31 + q + s;
        r = r * 69069 + 1;
    }
    return (int)h;
}
