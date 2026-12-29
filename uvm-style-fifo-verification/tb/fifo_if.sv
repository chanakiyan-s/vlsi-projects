// The one place where classes meet signals.
//
// *_drv signals are written by the drivers just after a rising clock edge.
// tb_top moves them to the DUT pins at the next falling edge, so pins never
// change near a rising edge. This does the job of a clocking block's output skew.
//
// The input ports show the DUT pins to the monitors. A monitor reads them at the
// rising edge and gets the values from just before the edge.
//
// The interface has fixed maximum widths, so the classes need no width parameters.
interface fifo_if (
    input logic        clk,
    input logic        rst_n, flush, wr_en, rd_en,
    input logic [31:0] wdata, rdata,
    input logic        rvalid, full, empty, almost_full, almost_empty, overflow, underflow,
    input logic [15:0] count
);
    logic        rst_n_drv, flush_drv, wr_en_drv, rd_en_drv;
    logic [31:0] wdata_drv;
endinterface
