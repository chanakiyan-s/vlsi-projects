`timescale 1ns/1ps
// =============================================================================
// Power-up sequence
//   wait 100 us -> PRECHARGE ALL -> INIT_REF x AUTO REFRESH -> LOAD MODE REGISTER
// Each command waits until the previous one has finished. `done` then stays high.
// =============================================================================
module sdram_init #(
    parameter T_INIT   = 10000,             // all times in clock cycles
    parameter T_RP     = 2,
    parameter T_RFC    = 7,
    parameter T_MRD    = 2,
    parameter INIT_REF = 8                  // the datasheet asks for at least 2
)(
    input  wire clk,
    input  wire rst_n,
    output reg  pre_all,                    // one-cycle command requests
    output reg  refresh,
    output reg  load_mode,
    output reg  done
);
    localparam WAIT = 2'd0, PRE = 2'd1, REF = 2'd2, MODE = 2'd3;
    localparam [31:0] C_INIT = T_INIT - 1, C_RP = T_RP - 1, C_RFC = T_RFC - 1, C_MRD = T_MRD - 1;
    localparam [31:0] C_NREF = INIT_REF - 1;

    reg [1:0]  state;                       // the step that is running now
    reg [17:0] timer;                       // clocks left in this step
    reg [3:0]  refs;                        // refreshes still to do

    wire step = (timer == 0) && !done;
    always @(*) begin
        pre_all   = step && state == WAIT;
        refresh   = step && (state == PRE || (state == REF && refs != 0));
        load_mode = step && state == REF && refs == 0;
    end

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            state <= WAIT;  timer <= C_INIT[17:0];  refs <= C_NREF[3:0];  done <= 1'b0;
        end else if (!step) begin
            if (!done) timer <= timer - 1'b1;
        end else case (state)
            WAIT: begin state <= PRE;  timer <= C_RP[17:0];  end
            PRE:  begin state <= REF;  timer <= C_RFC[17:0]; end
            REF:  if (refs != 0) begin refs <= refs - 1'b1;  timer <= C_RFC[17:0]; end
                  else begin state <= MODE;  timer <= C_MRD[17:0]; end
            MODE: done <= 1'b1;
        endcase
endmodule
