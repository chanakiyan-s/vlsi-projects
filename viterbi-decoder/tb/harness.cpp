// Fast C++ driver around the Verilated decoder core (viterbi_decoder).
//   harness ber  <rate> <EbN0_dB> <min_errors> <max_bits> <seed>
//       random data, own encoder, BPSK + Gaussian noise, SW-bit soft values.
//       Prints: EbN0 decoded_bits bit_errors frames frame_errors channel_errors
//   harness file <in> <out>
//       decodes soft frames written by check_commpy.py
#include "Vviterbi_decoder.h"
#include "verilated.h"
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <deque>
#include <random>
#include <string>
#include <vector>
#ifndef SOFT
#define SOFT 3
#endif
typedef std::vector<int> Bits;
static Vviterbi_decoder *d;
struct Step { int a, b, erase, last; };
static Bits cur;                                 // frame being received
static std::deque<Bits> done;

static void tick(const Step *s) {
    d->s_valid = s != nullptr;
    if (s) { d->s_a = s->a; d->s_b = s->b; d->s_erase = s->erase; d->s_last = s->last; }
    d->m_ready = 1;
    d->eval();
    if (d->m_valid) {
        cur.push_back(d->m_bit);
        if (d->m_last) { done.push_back(cur); cur.clear(); }
    }
    d->clk = 1; d->eval();
    d->clk = 0; d->eval();
}
static void reset() {
    d->clk = 0; d->rst_n = 0;
    for (int i = 0; i < 4; i++) tick(nullptr);
    d->rst_n = 1;
}
static const char *PA[] = {"1", "11", "110", "11010"};
static const char *PB[] = {"1", "10", "101", "10101"};
static const double RATE[] = {1/2., 2/3., 3/4., 5/6.};

static int ber(int rate, double ebn0, long min_err, long max_bits, int seed) {
    std::mt19937_64 rng(seed);
    std::normal_distribution<double> gauss;
    const int N = 1000, FULL = (1 << SOFT) - 1;
    const double sigma = std::sqrt(1 / (2 * RATE[rate] * std::pow(10, ebn0 / 10)));
    // Uniform quantiser. For 3 bits a step of 0.5 x signal level is a common choice
    const double step = (SOFT == 1) ? 1e9 : 4.0 / (1 << SOFT);
    const int len = std::string(PA[rate]).size();
    long bits = 0, err = 0, frames = 0, ferr = 0, chan = 0, sent = 0;
    std::deque<Bits> ref;
    auto channel = [&](int c) {
        double y = (c ? 1 : -1) + sigma * gauss(rng);
        sent++; chan += (y > 0) != c;
        int q = (SOFT == 1) ? (y > 0) : (int)std::floor(y / step) + (FULL + 1) / 2;
        return q < 0 ? 0 : q > FULL ? FULL : q;
    };
    auto score = [&]() {
        while (!done.empty()) {
            long e = 0;
            if (done.front().size() != ref.front().size()) { puts("length error"); exit(1); }
            for (int i = 0; i < N; i++) e += done.front()[i] != ref.front()[i];
            err += e; ferr += e != 0; frames++; bits += N;
            done.pop_front(); ref.pop_front();
        }
    };
    while (err < min_err && bits < max_bits) {
        Bits u(N);
        for (int &x : u) x = rng() & 1;
        ref.push_back(u);
        int w = 0;                                // bit 6 = newest
        for (int t = 0; t < N + 6; t++) {
            w = (w >> 1) | ((t < N ? u[t] : 0) << 6);
            Step s = {0, 0, 0, t == N + 5};
            if (PA[rate][t % len] == '1') s.a = channel(__builtin_parity(w & 0133)); else s.erase |= 1;
            if (PB[rate][t % len] == '1') s.b = channel(__builtin_parity(w & 0171)); else s.erase |= 2;
            tick(&s);
        }
        score();
    }
    for (int i = 0; i < 2000; i++) tick(nullptr);
    score();
    printf("%d %.2f %ld %ld %ld %ld %.5e\n", rate, ebn0, bits, err, frames, ferr, (double)chan / sent);
    return !ref.empty();
}

static int from_file(const char *in, const char *out) {
    FILE *f = fopen(in, "r"), *g = fopen(out, "w");
    int n, steps; size_t sent = 0;
    if (!f || !g || fscanf(f, "%d", &n) != 1) return 1;
    for (int k = 0; k < n; k++) {
        if (fscanf(f, "%d", &steps) != 1) return 1;
        for (int t = 0; t < steps; t++) {
            Step s;
            if (fscanf(f, "%d %d %d", &s.a, &s.b, &s.erase) != 3) return 1;
            s.last = t == steps - 1;
            tick(&s);
        }
        sent++;
    }
    for (int i = 0; i < 2000; i++) tick(nullptr);
    for (auto &fr : done) { for (int b : fr) fputc('0' + b, g); fputc('\n', g); }
    fclose(g);
    return done.size() != sent;
}

int main(int argc, char **argv) {
    d = new Vviterbi_decoder;
    reset();
    if (argc == 7 && std::string(argv[1]) == "ber")
        return ber(atoi(argv[2]), atof(argv[3]), atol(argv[4]), atol(argv[5]), atoi(argv[6]));
    if (argc == 4 && std::string(argv[1]) == "file") return from_file(argv[2], argv[3]);
    return 1;
}
