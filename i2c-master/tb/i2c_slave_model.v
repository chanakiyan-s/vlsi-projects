`timescale 1ns/1ps
// Behavioural 256-byte I2C memory, like a small EEPROM. It has no clock: it
// reacts to edges on SCL and SDA only, so it shares no logic with the design.
//   write: address+W, pointer, data, data, ...   (pointer steps by one)
//   read : address+R, data, data, ...            (from the current pointer)
module i2c_slave_model #(parameter [6:0] ADDR = 7'h50, parameter SEED = 1) (
    input wire scl, sda, output reg scl_pull, sda_pull
);
    reg [7:0] mem [0:255];
    reg [7:0] ptr, sh, txd;
    reg       active, sending, got_addr, got_ptr, ack;    // ack: my own when receiving, the master's when sending
    integer   n, nbytes, seed = SEED;
    // knobs set by the test
    integer   t_hold = 100;         // SDA change after SCL falls, ns
    integer   stretch_pct = 0;      // chance of stretching each SCL low
    integer   stretch_max = 0;      // longest stretch, ns
    integer   nack_from = -1;       // refuse data bytes from this index on
    integer   n_stretch = 0;

    initial begin scl_pull = 0; sda_pull = 0; active = 0; ptr = 0; n = 0; sending = 0; end

    always @(negedge sda) if (scl === 1'b1) begin   // START
        active = 1; sending = 0; got_addr = 0; got_ptr = 0; n = 0; nbytes = 0;
        sda_pull <= #(t_hold) 1'b0;
    end
    always @(posedge sda) if (scl === 1'b1) begin   // STOP
        active = 0; sda_pull <= #(t_hold) 1'b0;
    end
    always @(posedge scl) if (active) begin
        if (n < 8) sh = {sh[6:0], sda}; else if (sending) ack = !sda;
        n = n + 1;
    end
    always @(negedge scl) if (active) begin
        if (n == 8 && !sending) begin               // a byte arrived: answer it
            ack = 1;
            if (!got_addr) ack = (sh[7:1] == ADDR);
            else if (!got_ptr) begin ptr = sh; got_ptr = 1; end
            else if (nack_from >= 0 && nbytes >= nack_from) ack = 0;
            else begin mem[ptr] = sh; ptr = ptr + 1; nbytes = nbytes + 1; end
            sda_pull <= #(t_hold) ack;
        end else if (n == 8) sda_pull <= #(t_hold) 1'b0;    // let the master answer
        else if (n == 9) begin
            n = 0;
            sda_pull <= #(t_hold) 1'b0;
            if (!ack) active = 0;                   // NACK: wait for START or STOP
            else begin
                if (!got_addr) begin got_addr = 1; sending = sh[0]; end
                if (sending) begin
                    txd = mem[ptr]; ptr = ptr + 1;
                    sda_pull <= #(t_hold) !txd[7];
                end
            end
        end else if (sending) sda_pull <= #(t_hold) !txd[7-n];

        if (active && stretch_max > 0 && ($unsigned($random(seed)) % 100) < stretch_pct) begin
            n_stretch = n_stretch + 1;
            scl_pull = 1;
            #(1000 + $unsigned($random(seed)) % stretch_max) scl_pull = 0;
        end
    end
endmodule
