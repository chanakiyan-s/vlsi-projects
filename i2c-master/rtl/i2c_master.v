// =============================================================================
// I2C master, one byte per command, multi-master safe.
//
// A command is any useful mix of: START, one byte (write or read), STOP.
//   START + write(addr,W)  ->  write(data) ...  ->  write(data) + STOP
// Between commands the master keeps the bus by holding SCL low.
//
// Every SCL cycle is three phases:
//   P_LOW   SCL pulled low for t_low.  SDA moves a quarter of the way in.
//   P_RISE  SCL released. Wait until the *bus* really is high. A slave that
//           stretches the clock, or a slower master, keeps us here.
//   P_HIGH  Count the high time. Arbitration is checked here.
// `seg` says what the current SCL cycle is for: a bit, a repeated START, a STOP
// or a recovery pulse.
//
// The outputs only ever pull a line low (open drain):
//   assign scl = scl_pull ? 1'b0 : 1'bz;
// =============================================================================
module i2c_master #(parameter integer FILTER = 3) (
    input  wire        clk, rst_n,
    // timing, in clk cycles (keep constant while a command runs)
    input  wire [15:0] t_low,       // SCL low, repeated-START setup, bus-free time
    input  wire [15:0] t_high,      // SCL high, START hold, STOP setup
    input  wire [23:0] timeout,     // limit for a line stuck low, 0 = wait for ever
    // command
    input  wire        cmd_valid,
    output wire        cmd_ready,
    input  wire        cmd_start, cmd_write, cmd_read, cmd_stop,
    input  wire        cmd_nack,    // read only: 1 = NACK, for the last byte
    input  wire        cmd_recover, // free a slave that holds SDA low; used alone
    input  wire [7:0]  cmd_wdata,
    // response, a one-clock pulse. Status and data keep their value afterwards
    output reg         rsp_valid,
    output reg  [2:0]  rsp_status,
    output wire [7:0]  rsp_rdata,
    output reg         owner,       // this master holds the bus
    output wire        bus_busy,
    // pins
    input  wire        scl_i, sda_i,
    output reg         scl_pull, sda_pull
);
    localparam [2:0] ST_OK = 3'd0, ST_NACK = 3'd1, ST_ARB_LOST = 3'd2,
                     ST_TIMEOUT = 3'd3, ST_CMD_ERR = 3'd4, ST_STUCK = 3'd5;
    localparam [2:0] P_IDLE = 3'd0, P_FREE = 3'd1, P_START = 3'd2, P_LOW = 3'd3,
                     P_RISE = 3'd4, P_HIGH = 3'd5, P_SREL = 3'd6;
    localparam [1:0] SEG_BIT = 2'd0, SEG_RESTART = 2'd1, SEG_STOP = 2'd2, SEG_REC = 2'd3;

    wire scl, sda, free;
    i2c_filter #(.FILTER(FILTER)) u_fscl (.clk(clk), .rst_n(rst_n), .line_i(scl_i), .line_o(scl));
    i2c_filter #(.FILTER(FILTER)) u_fsda (.clk(clk), .rst_n(rst_n), .line_i(sda_i), .line_o(sda));
    i2c_bus_monitor u_mon (.clk(clk), .rst_n(rst_n), .scl(scl), .sda(sda),
        .t_buf(t_low), .timeout(timeout), .busy(bus_busy), .free(free));

    reg [2:0]  phase;
    reg [1:0]  seg;
    reg [23:0] cnt;
    reg [3:0]  bit_n;               // 0..7 data, 8 acknowledge; also recovery pulses
    reg [8:0]  tx, rx;              // {data, ack}, sent and received together
    reg        has_byte, is_write, do_stop;

    // ---- command check ----
    wire cmd_byte = cmd_write || cmd_read;
    wire cmd_bad  = cmd_recover ? (cmd_start || cmd_byte || cmd_stop)
                                : (!(cmd_start || cmd_byte || cmd_stop)
                                   || (cmd_write && cmd_read)
                                   || (!cmd_start && !owner));
    assign cmd_ready = (phase == P_IDLE);
    assign rsp_rdata = rx[8:1];

    // ---- phase timing ----
    wire [23:0] low24  = {8'd0, t_low};
    wire [23:0] high24 = {8'd0, t_high};
    wire [23:0] cnt1   = cnt + 24'd1;
    wire low_done   = cnt1 >= low24;
    wire high_done  = cnt1 >= ((seg == SEG_RESTART || seg == SEG_REC) ? low24 : high24);
    wire start_done = cnt1 >= high24;
    wire hold_done  = cnt1 >= (low24 >> 2);
    wire timed_out  = (timeout != 24'd0) && (cnt1 >= timeout);

    // ---- arbitration ----
    // Only bits this master sends can be lost: data bits of a write, and the
    // NACK of a read. In the other slots the slave is allowed to pull SDA low.
    wire my_bit   = is_write ? (bit_n != 4'd8) : (bit_n == 4'd8);
    wire bit_lost = my_bit && tx[8] && !sda;

    // Level SDA should take in the current SCL cycle
    wire sda_level = (seg == SEG_BIT) ? tx[8] : (seg != SEG_STOP);

    task finish(input [2:0] st);    // report, keep the lines as they are
        begin phase <= P_IDLE; rsp_valid <= 1'b1; rsp_status <= st; end
    endtask
    task let_go(input [2:0] st);    // report and leave the bus
        begin finish(st); scl_pull <= 1'b0; sda_pull <= 1'b0; owner <= 1'b0; end
    endtask
    task go(input [2:0] p);
        begin phase <= p; cnt <= 24'd0; end
    endtask
    task pull_scl(input [1:0] s);   // begin a new SCL cycle
        begin go(P_LOW); seg <= s; scl_pull <= 1'b1; end
    endtask

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            phase <= P_IDLE; seg <= SEG_BIT; cnt <= 24'd0; bit_n <= 4'd0;
            tx <= 9'h1FF; rx <= 9'd0; has_byte <= 1'b0; is_write <= 1'b0; do_stop <= 1'b0;
            rsp_valid <= 1'b0; rsp_status <= ST_OK; owner <= 1'b0;
            scl_pull <= 1'b0; sda_pull <= 1'b0;
        end else begin
            rsp_valid <= 1'b0;
            cnt <= cnt1;
            case (phase)
            // ------------------------------------------------ take a command
            P_IDLE: if (cmd_valid) begin
                if (cmd_bad) finish(ST_CMD_ERR);
                else begin
                    rsp_status <= ST_OK;
                    has_byte <= cmd_byte;
                    is_write <= cmd_write;
                    do_stop  <= cmd_stop || cmd_recover;   // recovery ends with a STOP
                    tx       <= cmd_write ? {cmd_wdata, 1'b1} : {8'hFF, cmd_nack};
                    bit_n    <= 4'd0;
                    if (cmd_recover)             pull_scl(SEG_REC);
                    else if (cmd_start && owner) pull_scl(SEG_RESTART);
                    else if (cmd_start)          go(P_FREE);
                    else if (cmd_byte)           pull_scl(SEG_BIT);
                    else                         pull_scl(SEG_STOP);
                end
            end
            // ------------------------------------------------ wait for the bus
            P_FREE: begin
                if (scl && sda) cnt <= 24'd0;    // only a line stuck low times out
                if (free) begin go(P_START); sda_pull <= 1'b1; owner <= 1'b1; end
                else if (timed_out) let_go(ST_TIMEOUT);
            end
            // ------------------------------------------------ SDA fell, SCL still high
            P_START: if (start_done || !scl) begin
                if (has_byte)     pull_scl(SEG_BIT);
                else if (do_stop) pull_scl(SEG_STOP);
                else begin finish(ST_OK); scl_pull <= 1'b1; end
            end
            // ------------------------------------------------ SCL cycle
            P_LOW: begin
                if (hold_done) sda_pull <= !sda_level;
                if (low_done)  begin go(P_RISE); scl_pull <= 1'b0; end
            end
            P_RISE:
                if (scl) begin
                    go(P_HIGH);
                    if (seg == SEG_BIT) rx <= {rx[7:0], sda};
                end else if (timed_out) let_go(ST_TIMEOUT);
            P_HIGH: case (seg)
                SEG_BIT:
                    if (scl && bit_lost) let_go(ST_ARB_LOST);
                    else if (high_done || !scl) begin   // !scl: a faster master ended the high time
                        tx    <= {tx[7:0], 1'b1};
                        bit_n <= bit_n + 4'd1;
                        if (bit_n != 4'd8) pull_scl(SEG_BIT);
                        else begin
                            if (is_write && rx[0]) rsp_status <= ST_NACK;
                            if (do_stop) pull_scl(SEG_STOP);
                            else begin
                                finish((is_write && rx[0]) ? ST_NACK : ST_OK);
                                scl_pull <= 1'b1;
                            end
                        end
                    end
                SEG_RESTART:
                    if (!scl || !sda)   let_go(ST_ARB_LOST);
                    else if (high_done) begin go(P_START); sda_pull <= 1'b1; end
                SEG_STOP:
                    if (!scl)           let_go(ST_ARB_LOST);
                    else if (high_done) begin go(P_SREL); sda_pull <= 1'b0; end
                default: // SEG_REC: clock until the slave lets SDA go, then START + STOP
                    if (high_done || !scl) begin
                        bit_n <= bit_n + 4'd1;
                        if (scl && sda)         begin go(P_START); sda_pull <= 1'b1; owner <= 1'b1; end
                        else if (bit_n == 4'd8) let_go(ST_STUCK);
                        else                    pull_scl(SEG_REC);
                    end
                endcase
            // ------------------------------------------------ STOP: SDA must really rise
            P_SREL:
                if (scl && sda)            let_go(rsp_status);
                else if (!scl || low_done) let_go(ST_ARB_LOST);
            default: let_go(ST_CMD_ERR);
            endcase
        end
endmodule
