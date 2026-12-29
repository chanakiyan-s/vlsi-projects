`timescale 1ns/1ps
// Runs a program on the pipeline with the M unit.
//   +hex=file    memory image, loaded into instruction and data memory
//   +exp=file    expected values, compared with the words the program stores from 0x3000 on
//   +n=count     how many
// A store to 0x3FFC ends the program. A store to 0x3FF0 is a time stamp (benchmarks).
module tb_cpu;
    parameter MUL_ARCH = 1, DIV_ARCH = 0, SKIP = 1, FUSE = 1;
    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;
    wire [31:0] ia, da, dwd, cyc, ret;
    wire        we;
    wire [2:0]  f3;
    reg  [31:0] im [0:4095], dm [0:4095], ex [0:1023];
    wire [31:0] w  = dm[da[13:2]] >> {da[1:0], 3'b000};
    wire [31:0] rd = (f3 == 0) ? {{24{w[7]}}, w[7:0]}   : (f3 == 1) ? {{16{w[15]}}, w[15:0]} :
                     (f3 == 4) ? {24'b0, w[7:0]}        : (f3 == 5) ? {16'b0, w[15:0]} : w;
    riscv_core #(.MUL_ARCH(MUL_ARCH), .DIV_ARCH(DIV_ARCH), .SKIP(SKIP), .FUSE(FUSE)) u_core (
        .clk(clk), .rst_n(rst_n), .imem_addr(ia), .imem_rdata(im[ia[13:2]]), .dmem_we(we),
        .dmem_funct3(f3), .dmem_addr(da), .dmem_wdata(dwd), .dmem_rdata(rd),
        .cycle_cnt(cyc), .instret_cnt(ret));

    reg [1023:0] hex, exp;
    integer i, n, errors = 0, t0 = 0;
    reg [31:0] mask;
    initial begin
        for (i = 0; i < 4096; i = i + 1) begin im[i] = 32'h13; dm[i] = 0; end
        for (i = 0; i < 1024; i = i + 1) ex[i] = 0;
        n = 0;
        if (!$value$plusargs("hex=%s", hex)) $finish;
        $readmemh(hex, im); $readmemh(hex, dm);
        if ($value$plusargs("n=%d", n)) if ($value$plusargs("exp=%s", exp)) $readmemh(exp, ex);
        #22 rst_n = 1;
        #50000000 $display("TIMEOUT"); $finish;
    end
    always @(posedge clk) if (rst_n && we) begin
        mask = (f3[1:0] == 0) ? 32'hff : (f3[1:0] == 1) ? 32'hffff : 32'hffffffff;
        dm[da[13:2]] <= (dm[da[13:2]] & ~(mask << {da[1:0], 3'b000})) | ((dwd & mask) << {da[1:0], 3'b000});
        if (da == 32'h3FF0) begin
            if (dwd != 0) $display("MARK %0d %0d", dwd, cyc - t0);
            t0 = cyc;
        end
        if (da == 32'h3FFC) begin
            for (i = 0; i < n; i = i + 1) if (dm[3072 + i] !== ex[i]) begin
                errors = errors + 1;
                if (errors < 4) $display("ERROR word %0d: %h, expected %h", i, dm[3072 + i], ex[i]);
            end
            $display("DONE %0d words compared, %0d errors, %0d clocks, %0d instructions", n, errors, cyc, ret);
            $finish;
        end
    end
endmodule
