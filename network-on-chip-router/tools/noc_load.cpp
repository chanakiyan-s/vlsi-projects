// Load test of a whole mesh (Verilator). Every node creates 4-flit packets at
// random times (Bernoulli process), waits in an endless source queue if the
// network is busy, and receives at full speed. All packets are checked.
//
//   argv: pattern(uniform|transpose|hotspot|tornado) load order(xy|mix) seed clocks
//   load = flits per node per clock
//   order: xy = all packets X first. mix = each packet picks XY or YX at random.
//          With O1TURN=1 the two kinds use separate VCs, with O1TURN=0 they share.
//
// Prints: accepted load, mean and 99 % latency, or the clock at which it locked.
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <random>
#include <vector>
#include "Vnoc_mesh.h"
#include "verilated.h"
#ifndef CV
#define CV 2
#define CD 5
#define CO 0
#endif
static const int NX = 8, NY = 8, N = NX * NY, V = CV, D = CD, FW = 34, LEN = 4;
static const int VCW = V > 2 ? 2 : 1;

template <class T> static uint64_t get(T& s, int lsb, int w) {
    const uint32_t* p = reinterpret_cast<const uint32_t*>(&s);
    uint64_t r = 0;
    for (int i = 0; i < w; i++) r |= uint64_t((p[(lsb + i) / 32] >> ((lsb + i) % 32)) & 1) << i;
    return r;
}
template <class T> static void put(T& s, int lsb, int w, uint64_t v) {
    uint32_t* p = reinterpret_cast<uint32_t*>(&s);
    for (int i = 0; i < w; i++) {
        uint32_t m = 1u << ((lsb + i) % 32);
        if ((v >> i) & 1) p[(lsb + i) / 32] |= m; else p[(lsb + i) / 32] &= ~m;
    }
}
struct Pkt { int dst; bool yx; long born; int seq; bool measured; };

int main(int argc, char** argv) {
    if (argc < 6) return 2;
    const char* pat = argv[1]; double load = atof(argv[2]); bool mix = !strcmp(argv[3], "mix");
    std::mt19937_64 rng(atoi(argv[4])); long clocks = atol(argv[5]);
    std::uniform_real_distribution<double> U(0, 1);
    Vnoc_mesh* t = new Vnoc_mesh;
    std::vector<Pkt> pk;
    std::vector<std::deque<int>> q(N);
    std::vector<int> sid(N * V, -1), spos(N * V, 0), scr(N * V, D), kid(N * V, -1);
    std::vector<int> cls(N, -1), rr(N, 0);
    t->rst_n = 0; t->clk = 0; t->eval(); t->clk = 1; t->eval(); t->clk = 0; t->rst_n = 1; t->eval();
    long warm = clocks / 4, accepted = 0, last_move = 0, bad = 0; long inside = 0; long locked = -1;
    std::vector<int> lat;
    for (long c = 0; c < clocks; c++) {
        // ---- look at the outputs (valid since the last clock edge) ----
        for (int n = 0; n < N; n++) {
            uint64_t credit = 0;
            if (get(t->ej_valid, n, 1)) {
                int v = get(t->ej_vc, n * VCW, VCW), k = n * V + v;
                uint64_t f = get(t->ej_flit, n * FW, FW); uint32_t d = uint32_t(f);
                bool head = (f >> 32) & 1, tail = (f >> 33) & 1;
                if (head) { if (kid[k] >= 0) bad++; kid[k] = d >> 7; if (kid[k] >= (int)pk.size()) { bad++; kid[k] = 0; } }
                if (kid[k] < 0) bad++;
                else {
                    Pkt& p = pk[kid[k]];
                    if (p.dst != n || head != (p.seq == 0) || tail != (p.seq == LEN - 1)) bad++;
                    if (!head && d != uint32_t(kid[k] * 8 + p.seq)) bad++;
                    p.seq++;
                    if (tail) { if (p.measured) lat.push_back(int(c - p.born)); kid[k] = -1; }
                }
                credit = 1ull << v; inside--; last_move = c; if (c >= warm) accepted++;
            }
            put(t->ej_credit, n * V, V, credit);
            uint64_t ic = get(t->inj_credit, n * V, V);
            for (int v = 0; v < V; v++) if ((ic >> v) & 1) { scr[n * V + v]++; last_move = c; }
        }
        if (inside > 0 && c - last_move > 2000) { locked = last_move; break; }
        // ---- create packets and send flits ----
        for (int n = 0; n < N; n++) {
            int x = n % NX, y = n / NX;
            if (U(rng) < load / LEN) {
                int d = int(rng() % N);
                if (!strcmp(pat, "transpose")) d = x * NX + y;
                else if (!strcmp(pat, "tornado")) d = y * NX + (x + NX / 2 - 1) % NX;
                else if (!strcmp(pat, "hotspot") && U(rng) < 0.1) d = 27;
                if (d != n) {       // packets to oneself do not load the network
                    q[n].push_back(int(pk.size()));
                    pk.push_back({d, mix && (rng() & 1), c, 0, c >= warm && c < clocks * 3 / 4});
                }
            }
            // The oldest waiting packet takes a free VC that it may use.
            if (!q[n].empty()) {
                Pkt& p = pk[q[n].front()];
                for (int v = 0; v < V; v++) {
                    if (CO && ((v >= V / 2) != p.yx)) continue;
                    if (sid[n * V + v] < 0) { sid[n * V + v] = q[n].front(); spos[n * V + v] = 0; q[n].pop_front(); break; }
                }
            }
            bool sent = false;
            for (int i = 0; i < V && !sent; i++) {
                int v = (rr[n] + i) % V, k = n * V + v;
                if (sid[k] >= 0 && scr[k] > 0) {
                    int id = sid[k]; Pkt& p = pk[id]; int s = spos[k];
                    uint32_t d = s == 0 ? (uint32_t(id) << 7 | uint32_t(p.yx) << 6 | (p.dst / NX) << 3 | (p.dst % NX))
                                        : uint32_t(id * 8 + s);
                    put(t->inj_flit, n * FW, FW, uint64_t(s == LEN - 1) << 33 | uint64_t(s == 0) << 32 | d);
                    put(t->inj_vc, n * VCW, VCW, v);
                    scr[k]--; inside++; sent = true; rr[n] = v + 1; last_move = c;
                    if (++spos[k] == LEN) sid[k] = -1;
                }
            }
            put(t->inj_valid, n, 1, sent);
        }
        // Inputs change while clk is low. The rising edge samples them.
        t->eval(); t->clk = 1; t->eval(); t->clk = 0; t->eval();
    }
    double acc = double(accepted) / N / double(clocks - warm), mean = 0;
    std::sort(lat.begin(), lat.end());
    for (int l : lat) mean += l;
    printf("%s,%d,%d,%d,%s,%.3f,", pat, V, D, CO, argv[3], load);
    if (locked >= 0) printf("LOCKED,%ld,,%ld,%ld\n", locked, inside, bad);
    else printf("%.4f,%.1f,%d,%zu,%ld\n", acc, lat.empty() ? 0 : mean / lat.size(),
                lat.empty() ? 0 : lat[lat.size() * 99 / 100], lat.size(), bad);
    delete t;
    return bad != 0;
}
