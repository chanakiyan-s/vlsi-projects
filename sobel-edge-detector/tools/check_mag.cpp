// Feeds every possible pair (Gx, Gy) of an 8-bit detector through sobel_mag and
// compares with floating-point sqrt() and atan2(). Also measures the error of
// the two strength formulas.
#include "Vsobel_mag.h"
#include "verilated.h"
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <deque>
struct Item { int gx, gy; };
int main() {
    Vsobel_mag t; t.rst_n = 0; t.go = 1; t.clk = 0; t.eval(); t.rst_n = 1;
    long total = 0, bad = 0;
    const double PI = std::acos(-1.0);
    for (int l1 = 1; l1 >= 0; l1--) {
        double worst_hi = 0, worst_lo = 0, sum = 0; long n = 0, dir_off = 0; double dir_worst = 0;
        std::deque<Item> q;
        auto check = [&]() {
            Item i = q.front(); q.pop_front(); total++;
            double len = std::sqrt(double(i.gx)*i.gx + double(i.gy)*i.gy);
            int a = std::max(std::abs(i.gx), std::abs(i.gy)), b = std::min(std::abs(i.gx), std::abs(i.gy));
            int want = l1 ? a + b : std::max(a, a - a/8 + b/2);
            int data = std::min(255, want >> 3);          // shift 3 shows all but the lowest bits
            if (t.out_data != data || t.out_edge != (want >= 700)) bad++;
            if (len >= 64) {                              // small values are dominated by rounding
                double e = want/len - 1; n++; sum += std::fabs(e);
                worst_hi = std::max(worst_hi, e); worst_lo = std::min(worst_lo, e);
            }
            if (i.gx || i.gy) {                           // exact direction, modulo 180 degrees
                double ang = std::atan2(double(i.gy), double(i.gx))*180/PI; if (ang < 0) ang += 180;
                int d = int(std::floor((ang + 22.5)/45)) % 4;
                if (t.out_dir != d) {
                    dir_off++;
                    double r = std::fmod(ang + 22.5, 45.0); dir_worst = std::max(dir_worst, std::min(r, 45 - r));
                }
            } else if (t.out_dir != 0) bad++;
        };
        for (int gx = -1020; gx <= 1020; gx++) for (int gy = -1020; gy <= 1020 + (gx == 1020 ? 4 : 0); gy++) {
            bool real = gy <= 1020;
            t.in_valid = real; t.gx = gx & 0x7FF; t.gy = gy & 0x7FF; t.in_misc = (l1 << 13) | (3 << 11) | 700;
            if (real) q.push_back({gx, gy});
            t.clk = 0; t.eval(); t.clk = 1; t.eval();
            if (t.out_valid) check();
        }
        if (!q.empty()) bad++;
        printf("%s: strength error %+.1f%% to %+.1f%%, mean %.1f%% | direction differs from atan2 in %ld of 4165681 pairs, never by more than %.3f degrees\n",
               l1 ? "|Gx|+|Gy|  " : "max formula", worst_lo*100, worst_hi*100, 100*sum/n, dir_off, dir_worst);
        if (dir_worst > 0.05) bad++;
    }
    printf("%ld results checked, %ld wrong\n", total, bad);
    return bad != 0;
}
