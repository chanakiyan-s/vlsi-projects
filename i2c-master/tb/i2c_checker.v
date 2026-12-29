`timescale 1ns/1ps
// Measures the real bus wires against the timing table of the I2C
// specification (NXP UM10204) and counts START and STOP conditions.
module i2c_checker (input wire scl, sda, input wire [1:0] mode, input wire enable);
    integer errors = 0, n_start = 0, n_stop = 0, n_scl = 0, n_rise = 0;
    real t_sr = 0, t_sf = 0, t_dr = 0, t_df = 0, t_d = 0, t_start = 0, t_stop = -1.0e9;
    real prev_rise = 0, min_period = 1.0e9;
    reg  first_fall = 0, in_xfer = 0, clean = 0;
    // limits in ns: 0 = Standard 100 kHz, 1 = Fast 400 kHz, 2 = Fast-mode Plus 1 MHz
    real LOW, HIGH, HDSTA, SUSTA, SUSTO, BUF, SUDAT, PER;
    always @* case (mode)
        0: begin LOW=4700; HIGH=4000; HDSTA=4000; SUSTA=4700; SUSTO=4000; BUF=4700; SUDAT=250; PER=10000; end
        1: begin LOW=1300; HIGH=600;  HDSTA=600;  SUSTA=600;  SUSTO=600;  BUF=1300; SUDAT=100; PER=2500;  end
        default:
           begin LOW=500;  HIGH=260;  HDSTA=260;  SUSTA=260;  SUSTO=260;  BUF=500;  SUDAT=50;  PER=1000;  end
    endcase
    task need(input real got, input real min, input [8*8-1:0] what);
        if (enable && got < min) begin
            errors = errors + 1;
            if (errors < 10) $display("  [TIMING] %0s = %0.0f ns, needs %0.0f ns, t=%0t", what, got, min, $time);
        end
    endtask
    always @(enable) clean = 0;     // skip measurements that span a switch-on

    always @(negedge sda) begin
        if (scl === 1'b1) begin     // START or repeated START
            if (clean) begin
                if (in_xfer) need($realtime - t_sr, SUSTA, "tSU;STA");
                else         need($realtime - t_stop, BUF, "tBUF");
            end
            n_start = n_start + 1; t_start = $realtime; first_fall = 1; in_xfer = 1; clean = 1;
        end
        t_d = $realtime;
    end
    always @(posedge sda) begin
        if (scl === 1'b1) begin     // STOP
            if (clean) need($realtime - t_sr, SUSTO, "tSU;STO");
            n_stop = n_stop + 1; t_stop = $realtime; in_xfer = 0;
        end
        t_d = $realtime;
    end
    always @(posedge scl) begin
        if (clean) begin
            need($realtime - t_sf, LOW, "tLOW");
            need($realtime - t_d, SUDAT, "tSU;DAT");
            if (!first_fall && n_scl > 0) begin
                need($realtime - prev_rise, PER, "period");
                if (enable && $realtime - prev_rise < min_period) min_period = $realtime - prev_rise;
            end
        end
        t_sr = $realtime; prev_rise = t_sr; n_scl = n_scl + 1; n_rise = n_rise + 1;
    end
    always @(negedge scl) begin
        if (clean) begin
            if (first_fall) need($realtime - t_start, HDSTA, "tHD;STA");
            else            need($realtime - t_sr, HIGH, "tHIGH");
        end
        if (first_fall) n_scl = 0;
        first_fall = 0; t_sf = $realtime;
    end
endmodule
