`timescale 1ns/1ps
// =============================================================================
// Speed table: share of all clocks in which the data bus carries data.
// 100 MHz, CAS latency 2, 16 pins, so 100% = 200 MB/s. Refresh is included.
// Every read is still checked, and so is every chip rule.
// =============================================================================
module tb_perf;
    localparam N = 10;
    reg [N-1:0] go = 0;
    wire [N-1:0] d;
    genvar g;
    integer errors = 0;
    generate for (g = 0; g < N; g = g + 1) begin : c
        localparam BL    = g == 7 ? 1 : g == 8 ? 2 : g == 9 ? 8 : 4;
        localparam DEPTH = g == 0 ? 1 : g == 1 ? 2 : g == 3 ? 8 : g == 5 ? 1 : 4;
        localparam OPEN  = !(g == 4 || g == 5);
        localparam MAP   = g == 6;
        sdram_env #(.BENCH(1), .BL(BL), .DEPTH(DEPTH), .OPEN_PAGE(OPEN), .ADDR_MAP(MAP), .ROW_W(12), .COL_W(8), .SEED(77)) e (go[g], d[g]);
        real u [0:4];  integer p;
        always @(posedge d[g]) begin
            e.find;
            for (p = 0; p < 5; p = p + 1) begin e.bench(p, 4000);  u[p] = e.util; end
            $display("%2d  %-6s %5d  %-12s | %8.1f %8.1f %8.1f %8.1f %8.1f", BL, OPEN ? "open" : "closed", DEPTH,
                MAP ? "bank,row,col" : "row,bank,col", u[0], u[1], u[2], u[3], u[4]);
            errors = errors + e.errors + e.chip.errors;
            e.run = 0;  next = g + 1;
        end
    end endgenerate
    integer next = 0;
    initial begin
        $display("Data bus use in percent                 |  seq rd   seq wr  rand rd rand r/w one bank");
        $display("BL page   depth  address map  |");
        while (next < N) begin #1 go[next] = 1;  @(next); end
        $display("%0d errors", errors);
        $finish;
    end
endmodule
