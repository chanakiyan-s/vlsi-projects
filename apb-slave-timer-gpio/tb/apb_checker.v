`timescale 1ns/1ps
// APB protocol checker. It knows nothing about the registers: it only checks
// bus rules, for the master (this testbench) as well as for the slave.
module apb_checker #(parameter integer WAIT_STATES = 0)(
    input wire pclk, input wire presetn,
    input wire psel, input wire penable, input wire pwrite,
    input wire [11:0] paddr, input wire [31:0] pwdata, input wire [3:0] pstrb,
    input wire [31:0] prdata, input wire pready, input wire pslverr
);
    integer errors = 0, checks = 0, b2b = 0;
    reg p_sel = 0, p_en = 0, p_done = 0;
    reg [48:0] p_bus = 0;
    wire [48:0] bus = {pwrite, paddr, pwdata, pstrb};
    integer waited = 0;

    task rule(input ok, input [8*48-1:0] m);
        begin
            checks = checks + 1;
            if (ok !== 1'b1) begin
                errors = errors + 1;
                if (errors < 15) $display("  [ERR] APB rule: %0s, t=%0t", m, $time);
            end
        end
    endtask

    always @(posedge pclk) begin
        if (!presetn) begin p_sel = 0; p_en = 0; p_done = 0; waited = 0; end
        else begin
            // master rules
            if (penable) rule(psel, "PENABLE without PSEL");
            if (psel && (!p_sel || p_done)) rule(!penable, "transfer must start with a setup phase");
            if (p_sel && !p_done) begin
                rule(psel && penable, "access phase must follow setup and hold until PREADY");
                rule(bus === p_bus, "address, control and data must stay stable");
            end
            if (psel && !pwrite) rule(pstrb == 0, "PSTRB must be low for a read");
            // slave rules
            if (psel && penable) begin
                rule(pready === (waited == WAIT_STATES), "PREADY after the wrong number of wait states");
                waited = waited + 1;
            end
            if (!(psel && penable && pready)) begin
                rule(pslverr === 1'b0, "PSLVERR outside the last cycle");
                rule(prdata === 32'd0, "PRDATA not quiet outside a read");
            end else rule(^{pslverr, prdata} !== 1'bx, "X on the response");
            if (psel && !penable && p_done) b2b = b2b + 1;
            p_done = psel && penable && pready;
            if (p_done) waited = 0;
            p_sel = psel; p_en = penable; p_bus = bus;
        end
    end
endmodule
