`timescale 1ns/1ps
// Watches one direction of a GMII link and judges every frame against the
// standard. It shares no code with the RTL. Read the last frame from f[] and the
// f_* signals in the clock cycle in which `done` is high.
module gmii_monitor #(parameter LOG = 0) (
    input wire clk, input wire rst_n,
    input wire [7:0] d, input wire en, input wire er
);
`include "crc_ref.vh"
    reg [7:0] f [0:16383];
    integer n = 0, i, fd = 0;
    reg     done = 0, f_fcs_ok = 0, f_er = 0;
    integer f_len = 0, f_gap = 0;               // length with FCS; idle clocks before the frame
    integer frames = 0, violations = 0, min_gap = 1 << 30, idle = 1 << 20, start_t = 0, clocks = 0;
    integer pre = 0;
    reg     in_f = 0, in_data = 0, seen_er = 0;
    reg [31:0] got;

    task bad(input [8*40-1:0] what);
        begin violations = violations + 1; if (violations < 10) $display("  GMII violation at %0t: %0s (%m)", $time, what); end
    endtask

    always @(posedge clk or negedge rst_n) if (!rst_n) begin
        in_f = 0; in_data = 0; idle = 1 << 20; done <= 0; n = 0;
    end else begin
        clocks = clocks + 1;
        done <= 0;
        if (en === 1'bx || (en && ^d === 1'bx)) bad("X on the bus");
        if (en) begin
            if (!in_f) begin
                in_f = 1; pre = 0; n = 0; in_data = 0; seen_er = 0; start_t = clocks;
                f_gap = idle;
                if (idle < min_gap) min_gap = idle;
                if (idle < 12) bad("gap shorter than 12 bytes");
            end
            if (er) seen_er = 1;
            if (!in_data) begin
                if (d == 8'hD5) begin
                    if (pre != 7) bad("preamble is not 7 bytes");
                    in_data = 1;
                end else begin
                    if (d != 8'h55) bad("wrong preamble byte");
                    pre = pre + 1;
                end
            end else begin f[n] = d; n = n + 1; end
            idle = 0;
        end else begin
            if (er) bad("tx_er without tx_en");
            if (d != 0) bad("data is not 0 while idle");
            if (in_f) begin
                in_f = 0;
                ref_start;
                for (i = 0; i < n-4; i = i + 1) ref_byte(f[i]);
                got = {f[n-1], f[n-2], f[n-3], f[n-4]};
                f_fcs_ok <= (n >= 5) && (got == ref_result(0));
                f_er <= seen_er; f_len <= n; done <= 1;
                if (!seen_er && n < 64) bad("frame shorter than 64 bytes");
                if (!seen_er && got != ref_result(0)) bad("wrong FCS");
                if (seen_er && got == ref_result(0)) bad("cut frame has a valid FCS");
                frames = frames + 1;
                if (LOG && fd != 0) begin
                    for (i = 0; i < n; i = i + 1) $fwrite(fd, "%02x", f[i]);
                    $fwrite(fd, "\n");
                end
            end
            idle = idle + 1;
        end
    end
endmodule
