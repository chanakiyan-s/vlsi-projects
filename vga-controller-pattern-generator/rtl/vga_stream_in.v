`timescale 1ns/1ps
// =============================================================================
// AXI4-Stream video input (user = first pixel of a frame, last = end of a line)
//   A monitor cannot wait. This block matches a stream that may stall with a
//   raster that may not, and finds the way back after any error:
//     HUNT  throw pixels away until a frame start is at the front, then hold it
//     RUN   entered at raster pixel (0,0) if a frame start is waiting there
//   Any error blackens the rest of that frame, and the next frame is whole again.
// =============================================================================
module vga_stream_in (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        pix_ce,
    input  wire        en,
    input  wire        de, sof, eol, eof,      // raster position
    output wire [23:0] rgb,
    input  wire        s_valid,
    output wire        s_ready,                // never depends on s_valid
    input  wire [23:0] s_data,
    input  wire        s_user,
    input  wire        s_last,
    output reg         err_underflow,          // one clock: a pixel was needed and not there
    output reg         err_sync                // one clock: user or last in the wrong place
);
    // one-entry input register, refilled in the clock in which it empties
    reg        q_valid, q_user, q_last;
    reg [23:0] q_data;
    reg        run;

    wire ok    = q_valid && (sof ? q_user : (run && !q_user));
    wire need  = en && de;
    wire drop  = en && !run && q_valid && !q_user;
    wire take  = pix_ce && ((need && ok) || drop);
    assign s_ready = !q_valid || take;
    assign rgb     = ok ? q_data : 24'd0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            q_valid <= 1'b0; q_user <= 1'b0; q_last <= 1'b0; q_data <= 24'd0;
        end else if (s_ready) begin
            q_valid <= s_valid; q_user <= s_user; q_last <= s_last; q_data <= s_data;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            run <= 1'b0; err_underflow <= 1'b0; err_sync <= 1'b0;
        end else begin
            err_underflow <= 1'b0;
            err_sync      <= 1'b0;
            if (pix_ce) begin
                if (!en) run <= 1'b0;
                else if (de) begin
                    if (ok) begin
                        run      <= !eof && (q_last == eol);
                        err_sync <= (q_last != eol);
                    end else begin
                        run <= 1'b0;
                        if (sof)      err_underflow <= 1'b1;           // no frame start in time
                        else if (run) begin
                            err_underflow <= !q_valid;
                            err_sync      <= q_valid;                  // a new frame too early
                        end
                    end
                end
            end
        end
    end
endmodule
