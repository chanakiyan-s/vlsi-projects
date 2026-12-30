/* CRC-32 bit by bit: one long chain of dependent operations, nothing to reorder */
#include <stdint.h>
int main_(void) {
    uint32_t c = 0xFFFFFFFFu;
    for (uint32_t i = 0; i < 256; i++) {
        c ^= (i * 7) & 255;
        for (int k = 0; k < 8; k++) c = (c >> 1) ^ (0xEDB88320u & (0u - (c & 1u)));
    }
    return (int)~c;
}
