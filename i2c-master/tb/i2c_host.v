`timescale 1ns/1ps
// One master (the design) plus the tasks that drive its command port.
// Two of these share the bus in the arbitration test.
module i2c_host (input wire clk, rst_n, input wire scl_i, sda_i, output wire scl_pull, sda_pull);
    reg [15:0] t_low = 70, t_high = 50; reg [23:0] timeout = 0;
    reg cmd_valid = 0, cmd_start = 0, cmd_write = 0, cmd_read = 0, cmd_stop = 0, cmd_nack = 0, cmd_recover = 0;
    reg [7:0] cmd_wdata = 0;
    wire cmd_ready, rsp_valid, owner, bus_busy; wire [2:0] rsp_status; wire [7:0] rsp_rdata;
    i2c_master #(.FILTER(3)) dut (.clk(clk), .rst_n(rst_n), .t_low(t_low), .t_high(t_high), .timeout(timeout),
        .cmd_valid(cmd_valid), .cmd_ready(cmd_ready), .cmd_start(cmd_start), .cmd_write(cmd_write),
        .cmd_read(cmd_read), .cmd_stop(cmd_stop), .cmd_nack(cmd_nack), .cmd_recover(cmd_recover),
        .cmd_wdata(cmd_wdata), .rsp_valid(rsp_valid), .rsp_status(rsp_status), .rsp_rdata(rsp_rdata),
        .owner(owner), .bus_busy(bus_busy),
        .scl_i(scl_i), .sda_i(sda_i), .scl_pull(scl_pull), .sda_pull(sda_pull));

    localparam [2:0] OK = 0, NACK = 1, ARB = 2, TMO = 3, CERR = 4, STUCK = 5;
    localparam [5:0] S = 6'b100000, W = 6'b010000, R = 6'b001000, P = 6'b000100, N = 6'b000010, REC = 6'b000001;
    reg [2:0] st; reg [7:0] rd;     // result of the last command
    integer n_retry = 0;

    task cmd(input [5:0] f, input [7:0] d); begin
        @(posedge clk); while (!cmd_ready) @(posedge clk);
        #1 {cmd_start, cmd_write, cmd_read, cmd_stop, cmd_nack, cmd_recover} = f; cmd_wdata = d; cmd_valid = 1;
        @(posedge clk); #1 cmd_valid = 0; cmd_wdata = 8'hxx;    // the design must have copied it
        while (!rsp_valid) begin @(posedge clk); #1; end
        st = rsp_status; rd = rsp_rdata;
    end endtask

    reg [7:0] buff [0:15];          // data to write, or data that was read
    integer i; reg again; integer sent;

    // Whole write. `sent` = data bytes acknowledged. Starts again after a lost arbitration.
    task mem_write(input [6:0] a, input [7:0] p, input integer len); begin
        again = 1;
        while (again) begin
            again = 0; sent = 0;
            cmd(S|W, {a, 1'b0});
            if (st == OK) cmd(len == 0 ? (W|P) : W, p);
            for (i = 0; i < len && st == OK; i = i + 1) begin
                cmd(i == len-1 ? (W|P) : W, buff[i]);
                if (st == OK) sent = sent + 1;
            end
            if (st == NACK && owner) begin cmd(P, 0); st = (st == OK) ? NACK : st; end
            if (st == ARB) begin again = 1; n_retry = n_retry + 1; end
        end
    end endtask
    // Set the pointer, repeated START, read `len` bytes, NACK the last one, STOP
    task mem_read(input [6:0] a, input [7:0] p, input integer len); begin
        again = 1;
        while (again) begin
            again = 0;
            cmd(S|W, {a, 1'b0});
            if (st == OK) cmd(W, p);
            if (st == OK) cmd(S|W, {a, 1'b1});
            for (i = 0; i < len && st == OK; i = i + 1) begin
                cmd(i == len-1 ? (R|N|P) : R, 0);
                buff[i] = rd;
            end
            if (st == NACK && owner) begin cmd(P, 0); st = (st == OK) ? NACK : st; end
            if (st == ARB) begin again = 1; n_retry = n_retry + 1; end
        end
    end endtask
endmodule
