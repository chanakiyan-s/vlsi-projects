`timescale 1ns/1ps
// =============================================================================
// Speed table: share of all clocks in which the data bus carries data, refresh
// included. Every read is still checked, and so is every chip rule.
//  100 MHz: -75 chip, CAS latency 2.   167 MHz: -6A chip, CAS latency 3.
// =============================================================================
module tb_perf;
    localparam N = 14;
    reg [N-1:0] go = 0;
    wire [N-1:0] d;
    genvar g;
    integer errors = 0;
    //  0-2 look-ahead at 100 MHz, 3 closed page, 4 other address map, 5-7 burst length,
    //  8-10 look-ahead at 167 MHz, 11 closed page, 12-13 look-ahead with burst 8
    generate for (g = 0; g < N; g = g + 1) begin : c
        localparam FAST  = g >= 8;
        localparam BL    = g == 5 ? 1 : g == 6 ? 2 : (g == 7 || g >= 12) ? 8 : 4;
        localparam DEPTH = (g == 0 || g == 8 || g == 12) ? 1 : (g == 1 || g == 9) ? 2 : 4;
        localparam OPEN  = !(g == 3 || g == 11);
        localparam MAP   = g == 4;
        sdram_env #(.BENCH(1), .CLK_PS(FAST ? 6000 : 10000), .CL(FAST ? 3 : 2), .GRADE(FAST ? 1 : 0), .BL(BL),
            .DEPTH(DEPTH), .OPEN_PAGE(OPEN), .ADDR_MAP(MAP), .ROW_W(12), .COL_W(9), .SEED(77)) e (go[g], d[g]);
        real u [0:4];  integer p;
        always @(posedge d[g]) begin
            e.find;
            for (p = 0; p < 5; p = p + 1) begin e.bench(p, 4000);  u[p] = e.util; end
            $display("%4d %2d  %-6s %5d  %-12s | %8.1f %8.1f %8.1f %8.1f %8.1f", FAST ? 167 : 100, BL, OPEN ? "open" : "closed",
                DEPTH, MAP ? "bank,row,col" : "row,bank,col", u[0], u[1], u[2], u[3], u[4]);
            errors = errors + e.errors + e.chip.errors;
            e.run = 0;  next = g + 1;
        end
    end endgenerate
    integer next = 0;
    initial begin
        $display("Data bus use in percent                      |  seq rd   seq wr  rand rd rand r/w one bank");
        $display(" MHz BL page   depth  address map  |");
        while (next < N) begin #1 go[next] = 1;  @(next); end
        $display("%0d errors", errors);
        $finish;
    end
endmodule
