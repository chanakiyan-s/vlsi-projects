`timescale 1ns/1ps
// Simulation model of cdc_sync, compiled instead of rtl/cdc_sync.v.
// A bit that changes inside the window before the clock edge, or just
// after it, is captured as old or new at random, separately for each bit. That is
// what the rest of the chip sees after a flop has gone metastable and settled.
module cdc_sync #(parameter W = 1, parameter STAGES = 2) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire [W-1:0] d,
    output wire [W-1:0] q
);
    reg [W-1:0] st [0:STAGES-1];
    real        t_chg [0:W-1];
    reg [W-1:0] d_old, d_new, got;
    integer i, s;
    initial for (i = 0; i < W; i = i + 1) t_chg[i] = -1.0e9;
    genvar g;
    generate for (g = 0; g < W; g = g + 1) begin : g_t
        always @(d[g]) t_chg[g] = $realtime;
    end endgenerate

    always @(posedge clk or negedge rst_n)
        if (!rst_n) for (s = 0; s < STAGES; s = s + 1) st[s] <= {W{1'b0}};
        else begin
            for (s = 1; s < STAGES; s = s + 1) st[s] <= st[s-1];
            d_old = d;
            got    = d;
            if (cdc_cfg.window > 0) begin
                for (i = 0; i < W; i = i + 1)
                    if ($realtime - t_chg[i] < cdc_cfg.window && ($urandom & 1)) begin
                        got[i] = ~d_old[i]; cdc_cfg.late = cdc_cfg.late + 1;
                    end
                #(cdc_cfg.hold) d_new = d;              // hold side of the window
                for (i = 0; i < W; i = i + 1)
                    if (d_new[i] !== d_old[i] && ($urandom & 1)) begin
                        got[i] = d_new[i]; cdc_cfg.early = cdc_cfg.early + 1;
                    end
            end
            if (rst_n) st[0] <= got;
        end
    integer r;
    always @(negedge rst_n) for (r = 0; r < STAGES; r = r + 1) st[r] <= {W{1'b0}};
    assign q = st[STAGES-1];
endmodule
