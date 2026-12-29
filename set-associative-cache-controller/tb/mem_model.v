`timescale 1ns/1ps
// =============================================================================
// Main memory with random delays, plus a protocol checker for the memory port
// -----------------------------------------------------------------------------
// stall = 0 : no wait states.  stall = 1..90 : percent of clocks that wait.
// Read data is X whenever rvalid is low, so using it at the wrong time shows up.
// =============================================================================
module mem_model #(
    parameter ADDR_W = 14,
    parameter LINE_WORDS = 4
)(
    input  wire              clk, rst_n,
    input  wire [6:0]        stall,
    input  wire              req_valid,
    output reg               req_ready,
    input  wire              req_we,
    input  wire [ADDR_W-1:0] req_addr,
    input  wire              wvalid,
    output reg               wready,
    input  wire [31:0]       wdata,
    input  wire              wlast,
    output reg               rvalid,
    output reg  [31:0]       rdata
);
    localparam WORDS = 1 << (ADDR_W-2);
    reg [31:0] mem [0:WORDS-1];
    integer viol = 0;
    integer cov_wstall = 0, cov_cstall = 0;

    // state: 0 idle, 1 reading, 2 writing
    reg [1:0]  st;
    integer    base, cnt;

    function pass(input [6:0] pct);
        pass = ($unsigned($random) % 100) >= pct;
    endfunction

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            st <= 0; cnt <= 0; base <= 0;
            req_ready <= 0; wready <= 0; rvalid <= 0; rdata <= 32'hxxxxxxxx;
        end else begin
            rvalid <= 0; rdata <= 32'hxxxxxxxx;           // X unless valid
            case (st)
                0: begin
                    req_ready <= pass(stall);
                    if (req_valid && req_ready) begin
                        base <= req_addr >> 2;
                        req_ready <= 0;
                        cnt <= 0;
                        if (req_we) begin st <= 2; wready <= pass(stall); end
                        else if (pass(stall)) begin
                            rvalid <= 1; rdata <= mem[req_addr >> 2]; cnt <= 1; st <= 1;
                        end else st <= 1;
                    end
                end
                1: if (cnt == LINE_WORDS) begin st <= 0; req_ready <= pass(stall); end
                   else if (pass(stall)) begin
                       rvalid <= 1; rdata <= mem[base + cnt]; cnt <= cnt + 1;
                   end
                2: begin
                    wready <= pass(stall);
                    if (wvalid && wready) begin
                        mem[base + cnt] <= wdata;
                        cnt <= cnt + 1;
                        if (cnt == LINE_WORDS-1) begin
                            st <= 0; wready <= 0; req_ready <= pass(stall);
                        end
                    end
                end
            endcase
        end

    // ------------------------------------------------------- protocol checker
    reg              p_req, p_w, p_we, p_last;
    reg [ADDR_W-1:0] p_addr;
    reg [31:0]       p_data;
    task bad(input [8*40-1:0] msg);
        begin
            viol = viol + 1;
            if (viol <= 5) $display("  [PROTOCOL] %0s, t=%0t", msg, $time);
        end
    endtask
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin p_req <= 0; p_w <= 0; end
        else begin
            if (^{req_valid, wvalid} === 1'bx) bad("valid is X");
            if (p_req && !(req_valid && req_we === p_we && req_addr === p_addr))
                bad("command changed before ready");
            if (p_w && !(wvalid && wdata === p_data && wlast === p_last))
                bad("write data changed before ready");
            if (req_valid && (req_addr % (4*LINE_WORDS)) !== 0) bad("address not line aligned");
            if (req_valid && st != 0 && !(st == 1 && cnt == LINE_WORDS)) bad("command during a burst");
            if (wvalid && st != 2) bad("write data without a write command");
            if (wvalid && wready && (^wdata === 1'bx)) bad("write data is X");
            if (wvalid && wready && wlast !== (cnt == LINE_WORDS-1)) bad("wlast on the wrong beat");
            if (req_valid && !req_ready) cov_cstall = cov_cstall + 1;
            if (wvalid && !wready)       cov_wstall = cov_wstall + 1;
            p_req <= req_valid && !req_ready; p_we <= req_we; p_addr <= req_addr;
            p_w   <= wvalid && !wready; p_data <= wdata; p_last <= wlast;
        end
endmodule
