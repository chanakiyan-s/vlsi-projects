// Functional coverage without covergroups (Verilator 5.020 does not support them).
// cov_point is a table of counters with up to three dimensions: a coverpoint has one
// dimension, a cross has two or three. Bins can be marked impossible.
`timescale 1ns/1ps
package cov_pkg;

  class cov_point;
    string name;
    int    d0, d1, d2;
    int    hits[];
    bit    ok[];                 // 1: this bin can be reached and is counted
    int    n_ok, n_hit, n_bad;   // reachable bins, bins hit, hits of "impossible" bins

    function new(string name, int d0, int d1 = 1, int d2 = 1);
      this.name = name; this.d0 = d0; this.d1 = d1; this.d2 = d2;
      hits = new[d0 * d1 * d2];
      ok   = new[d0 * d1 * d2];
      foreach (ok[i]) begin ok[i] = 1; hits[i] = 0; end
      n_ok = d0 * d1 * d2;
      n_hit = 0; n_bad = 0;
    endfunction

    function int idx(int i, int j, int k);
      return (i * d1 + j) * d2 + k;
    endfunction

    function void ignore(int i, int j = 0, int k = 0);
      int x = idx(i, j, k);
      if (ok[x]) begin ok[x] = 0; n_ok--; end
    endfunction

    function void sample(int i, int j = 0, int k = 0);
      int x;
      if (i < 0 || i >= d0 || j < 0 || j >= d1 || k < 0 || k >= d2) begin
        n_bad++;
        return;
      end
      x = idx(i, j, k);
      if (!ok[x]) begin
        if (hits[x] == 0) $display("COVERAGE ERROR: bin %s[%0d][%0d][%0d] was called impossible, but it was hit", name, i, j, k);
        n_bad++;
      end
      if (hits[x] == 0 && ok[x]) n_hit++;
      hits[x]++;
    endfunction

    function int holes();
      return n_ok - n_hit;
    endfunction

    // The n-th open bin, as coordinates
    function void get_hole(int n, output int i, output int j, output int k);
      int left = n;
      i = 0; j = 0; k = 0;
      foreach (hits[x])
        if (ok[x] && hits[x] == 0) begin
          if (left == 0) begin
            i = x / (d1 * d2); j = (x / d2) % d1; k = x % d2;
            return;
          end
          left--;
        end
    endfunction
  endclass
endpackage
