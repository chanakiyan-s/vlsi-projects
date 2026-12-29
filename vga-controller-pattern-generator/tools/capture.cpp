// Plays the cable between the controller and the monitor: records what leaves the
// RTL in each pixel clock and sends it to stdout as 32-bit words:
//   bit 26 de, bit 25 vsync, bit 24 hsync, bits 23-0 colour
// usage: capture mode pattern osd color(hex) skip_clocks record_clocks [image.rgb]
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <vector>
#include "Vvga_controller.h"

int main(int argc, char** argv) {
    Vvga_controller d;
    int mode = atoi(argv[1]), pattern = atoi(argv[2]), osd = atoi(argv[3]);
    unsigned color = strtoul(argv[4], 0, 16);
    long skip = atol(argv[5]), rec = atol(argv[6]);
    std::vector<unsigned char> img;
    int w = 0; long pos = 0;
    if (argc > 8) {                                    // picture for the stream input
        w = atoi(argv[8]);
        FILE* f = fopen(argv[7], "rb"); int c;
        while ((c = fgetc(f)) != EOF) img.push_back(c);
        fclose(f);
    }
    long npix = img.size() / 3;
    auto src = [&] {
        d.s_valid = npix > 0 && d.rst_n;      // AXI: valid is low in reset
        if (!npix) return;
        d.s_user = pos == 0; d.s_last = pos % w == w - 1;
        d.s_data = img[3*pos] << 16 | img[3*pos+1] << 8 | img[3*pos+2];
    };
    auto tick = [&] {
        d.eval();
        bool taken = d.s_valid && d.s_ready;
        d.clk = 1; d.eval(); d.clk = 0;
        if (taken) { pos = (pos + 1) % npix; }
        src(); d.eval();
    };
    d.rst_n = 1; d.eval(); d.rst_n = 0; d.pix_ce = 0; src(); tick(); tick(); d.rst_n = 1; src();
    d.cfg_mode = mode; d.cfg_pattern = pattern; d.cfg_osd = osd; d.cfg_color = color; d.cfg_load = 1; tick();
    d.cfg_load = 0; d.pix_ce = 1;
    while (skip--) tick();
    long uf = 0, sy = 0;
    std::vector<uint32_t> out(rec);
    for (long i = 0; i < rec; i++) {
        tick(); uf += d.err_underflow; sy += d.err_sync;
        out[i] = d.vga_de << 26 | d.vga_vs << 25 | d.vga_hs << 24 | d.vga_r << 16 | d.vga_g << 8 | d.vga_b;
    }
    fwrite(out.data(), 4, rec, stdout);
    if (uf || sy) { fprintf(stderr, "stream errors: %ld %ld\n", uf, sy); return 1; }
    return 0;
}
