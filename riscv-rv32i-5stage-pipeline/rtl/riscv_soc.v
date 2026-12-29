`timescale 1ns/1ps
// Minimal SoC: core + instruction ROM + data RAM
module riscv_soc #(parameter INIT = "sw/program.hex") (
    input  wire        clk,
    input  wire        rst_n,
    output wire [31:0] cycle_cnt,
    output wire [31:0] instret_cnt,
    // exposed data bus (for test harness "tohost" monitoring)
    output wire        dbg_we,
    output wire [31:0] dbg_addr,
    output wire [31:0] dbg_wdata
);
    wire [31:0] imem_addr, imem_rdata, dmem_addr, dmem_wdata, dmem_rdata;
    wire [2:0]  dmem_f3;
    wire        dmem_we;

    riscv_core u_core (
        .clk(clk), .rst_n(rst_n),
        .imem_addr(imem_addr), .imem_rdata(imem_rdata),
        .dmem_we(dmem_we), .dmem_funct3(dmem_f3), .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata), .dmem_rdata(dmem_rdata),
        .cycle_cnt(cycle_cnt), .instret_cnt(instret_cnt));

    imem #(.WORDS(1024), .INIT(INIT)) u_imem (.addr(imem_addr), .instr(imem_rdata));
    dmem #(.WORDS(1024)) u_dmem (.clk(clk), .we(dmem_we), .funct3(dmem_f3),
                                 .addr(dmem_addr), .wdata(dmem_wdata), .rdata(dmem_rdata));

    assign dbg_we = dmem_we; assign dbg_addr = dmem_addr; assign dbg_wdata = dmem_wdata;
endmodule
