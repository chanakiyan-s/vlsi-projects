`timescale 1ns/1ps
// Runs one program on the CPU and writes every retired instruction to a file.
// tools/run_cpu.py compares that file with an instruction set simulator.
//   +hex=<file> +trace=<file> +en=<0|1>
module cpu_tb;
    parameter PRED = 2;
    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;
    reg [8*200-1:0] hex, trace;
    integer en = 1, f, stalls = 0, redirects = 0, mis_cond = 0, conds = 0, rets = 0, mis_ret = 0;

    wire [31:0] ia, id, da, dw, dr, cyc, ins; wire [2:0] f3; wire we;
    riscv_core_bp #(.PRED(PRED)) core (.clk(clk), .rst_n(rst_n), .bp_en(en != 0), .imem_addr(ia), .imem_rdata(id),
        .dmem_we(we), .dmem_funct3(f3), .dmem_addr(da), .dmem_wdata(dw), .dmem_rdata(dr), .cycle_cnt(cyc), .instret_cnt(ins));
    reg [31:0] rom [0:1023];
    assign id = rom[ia[11:2]];
    dmem u_dmem (.clk(clk), .we(we), .funct3(f3), .addr(da), .wdata(dw), .rdata(dr));

    // Each instruction that reaches EX must have been announced to the predictor exactly
    // once. A second announcement during a stall would shift the history or move the
    // return stack twice. The program still runs correctly then, only slower, so
    // comparing results cannot find it.
    reg [31:0] told [0:15];
    integer head = 0, tail = 0, protocol = 0;
    always @(posedge clk) if (rst_n) begin
        if (core.idex_valid) begin
            if (head == tail || told[head % 16] !== core.idex_pc) protocol = protocol + 1;
            head = head + 1;
        end
        if (core.redirect) head = tail;
        else if (core.u_bp.if_valid) begin told[tail % 16] = core.pc; tail = tail + 1; end
    end

    wire last = we && da == 32'h400;

    always @(posedge clk) if (rst_n) begin
        // in the last clock, whatever is in EX is younger than the final store
        if (core.stall    && !last) stalls    = stalls + 1;
        if (core.redirect && !last) redirects = redirects + 1;
        if (core.idex_valid && core.idex_kind == 1) begin conds = conds + 1; mis_cond = mis_cond + core.redirect; end
        if (core.idex_valid && core.idex_kind == 4) begin rets  = rets  + 1; mis_ret  = mis_ret  + core.redirect; end
        if (core.memwb_valid)
            if (core.memwb_rw && core.memwb_rd != 0) $fwrite(f, "%h x%0d %h\n", core.memwb_pc4 - 4, core.memwb_rd, core.wb_data);
            else                                     $fwrite(f, "%h\n", core.memwb_pc4 - 4);
        if (last) begin
            // the store is in MEM: the instructions before it have left WB or are in it now
            $display("done tohost=%0d cycles=%0d instret=%0d stalls=%0d redirects=%0d conds=%0d mis_cond=%0d rets=%0d mis_ret=%0d protocol=%0d",
                dw, cyc, ins, stalls, redirects, conds, mis_cond, rets, mis_ret, protocol);
            $fclose(f); $finish;
        end
    end
    integer k;
    initial begin
        for (k = 0; k < 1024; k = k + 1) rom[k] = 32'h13;
        if (!$value$plusargs("hex=%s", hex) || !$value$plusargs("trace=%s", trace)) $finish;
        k = $value$plusargs("en=%d", en);
        $readmemh(hex, rom); f = $fopen(trace, "w");
        #22 rst_n = 1;
        #3_000_000 $display("TIMEOUT"); $finish;
    end
endmodule
