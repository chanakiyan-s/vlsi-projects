`timescale 1ns/1ps
// AXI4-Lite protocol checker. Watches the bus only and knows nothing about the
// design's insides. Written in plain Verilog so that Icarus can run it; each
// rule maps directly to an SVA property (see the README).
module axil_checker (
    input wire aclk, aresetn,
    input wire [7:0] awaddr, input wire awvalid, awready,
    input wire [35:0] w, input wire wvalid, wready,
    input wire [1:0] bresp, input wire bvalid, bready,
    input wire [7:0] araddr, input wire arvalid, arready,
    input wire [33:0] r, input wire rvalid, rready
);
    integer errors = 0, n_aw = 0, n_w = 0, n_b = 0, n_ar = 0, n_r = 0;
    reg p_ok = 0, p_aw, p_w, p_b, p_ar, p_r;
    reg [7:0] p_awaddr, p_araddr; reg [35:0] p_wd; reg [1:0] p_bresp; reg [33:0] p_rd;

    task bad(input [8*48-1:0] m);
        begin errors = errors + 1; if (errors < 10) $display("  [PROTOCOL] %0s, t=%0t", m, $time); end
    endtask

    always @(posedge aclk) if (!aresetn) begin
        p_ok <= 0; n_aw = 0; n_w = 0; n_b = 0; n_ar = 0; n_r = 0;
        if (bvalid !== 0 || rvalid !== 0) bad("VALID high during reset");
    end else begin
        // Rule 1: once VALID is high it stays high, with stable payload, until READY
        if (p_ok) begin
            if (p_aw && (!awvalid || awaddr !== p_awaddr)) bad("AW changed before AWREADY");
            if (p_w  && (!wvalid  || w      !== p_wd))     bad("W changed before WREADY");
            if (p_b  && (!bvalid  || bresp  !== p_bresp))  bad("B changed before BREADY");
            if (p_ar && (!arvalid || araddr !== p_araddr)) bad("AR changed before ARREADY");
            if (p_r  && (!rvalid  || r      !== p_rd))     bad("R changed before RREADY");
        end
        // Rule 2: a response needs a finished request first
        if (bvalid && (n_b >= n_aw || n_b >= n_w)) bad("BVALID before AW and W completed");
        if (rvalid && (n_r >= n_ar))               bad("RVALID before AR completed");
        // Rule 3: no unknown values on control or valid payload
        if (^{awready, wready, bvalid, arready, rvalid} === 1'bx) bad("X on a control signal");
        if (rvalid && ^r === 1'bx) bad("X on read data");

        p_ok <= 1;
        p_aw <= awvalid && !awready; p_awaddr <= awaddr;
        p_w  <= wvalid && !wready;   p_wd <= w;
        p_b  <= bvalid && !bready;   p_bresp <= bresp;
        p_ar <= arvalid && !arready; p_araddr <= araddr;
        p_r  <= rvalid && !rready;   p_rd <= r;
        if (awvalid && awready) n_aw = n_aw + 1;
        if (wvalid && wready)   n_w  = n_w + 1;
        if (bvalid && bready)   n_b  = n_b + 1;
        if (arvalid && arready) n_ar = n_ar + 1;
        if (rvalid && rready)   n_r  = n_r + 1;
    end
endmodule
