/* linked list: each load needs the address from the load before it, with other work beside it */
#include <stdint.h>
#define N 128
static struct node { uint16_t next; uint16_t val; uint32_t key; } n[N];
int main_(void) {
    for (unsigned i = 0; i < N; i++) { n[i].next = (uint16_t)((i * 37 + 11) % N); n[i].val = (uint16_t)(i * 3); n[i].key = i * 0x9E3779B1u; }
    uint32_t s = 0, h = 7, p = 0;
    for (int k = 0; k < 1500; k++) {
        s += n[p].val ^ n[p].key;
        h = (h << 5) + h + (uint32_t)k; h ^= h >> 7; h += s << 1;
        p = n[p].next;
    }
    return (int)(s ^ h);
}
