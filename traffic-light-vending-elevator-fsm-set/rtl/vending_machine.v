// Vending machine: takes 5, 10 and 20 rupee coins, sells N items, gives change
// from the coins it really has. All money inside is counted in units of 5 rupees.
//
// Control FSM (4 states) plus datapath (credit, coin tubes, stock).
//   IDLE   take coins, wait for a button
//   CHECK  sold out? enough money? can the change be paid?  one clock
//   VEND   motor runs until the drop sensor sees the item, or a time limit
//   PAY    give back whatever credit is left, one coin at a time
`default_nettype none
module vending_machine #(
    parameter N          = 4,
    parameter IW         = 2,                               // bits of an item number
    parameter [5*N-1:0] PRICE = {5'd13, 5'd7, 5'd4, 5'd2},  // units, item 0 on the right
    parameter MAX_CREDIT = 20,                              // units: 100 rupees
    parameter TUBE_CAP   = 31,                              // coins per tube, >= MAX_CREDIT
    parameter VEND_TICKS = 8,
    parameter IDLE_TICKS = 30
) (
    input  wire          clk,
    input  wire          rst_n,
    input  wire          tick,
    // coin acceptor: one pulse per coin, answered one clock later
    input  wire          coin_valid,
    input  wire [1:0]    coin_type,      // 0: 5, 1: 10, 2: 20 rupees, 3: unknown metal
    output reg           coin_keep,
    output reg           coin_return,
    // buttons, one pulse per press
    input  wire          sel_valid,
    input  wire [IW-1:0] sel_item,
    input  wire          cancel,
    // motors and drop sensor
    output wire [N-1:0]  motor,
    input  wire          drop,
    // change hopper, valid/ready
    output wire          pay_valid,
    output wire [1:0]    pay_type,
    input  wire          pay_ready,
    // display
    output wire [4:0]    credit_o,
    output reg  [1:0]    msg,            // one pulse: 1 sold out, 2 more money, 3 no change
    output wire          exact_only,     // lamp "please pay the exact amount"
    // service door: honoured only when no customer is active
    input  wire          svc_wr,
    input  wire [2:0]    svc_addr,       // 0..3 stock of an item, 4..6 coins in a tube
    input  wire [4:0]    svc_data,
    output wire          svc_ready,
    output reg  [15:0]   sales,          // units sold
    output reg  [15:0]   box             // units that fell into the cash box
);
    localparam [1:0] IDLE = 0, CHECK = 1, VEND = 2, PAY = 3;
    localparam [1:0] M_NONE = 0, M_SOLD = 1, M_MONEY = 2, M_CHANGE = 3;

    reg [1:0]    state;
    reg [4:0]    credit;
    reg [4:0]    tube5, tube10, tube20;
    reg [4:0]    stock [0:N-1];
    reg [N-1:0]  jam;                    // motor ran but nothing fell
    reg [IW-1:0] item;
    reg [5:0]    timer;

    // ---- coin side ------------------------------------------------------
    wire [4:0] coin_val = 5'd1 << coin_type;
    wire       room     = {1'b0, credit} + {1'b0, coin_val} <= MAX_CREDIT[5:0];
    wire       take     = coin_valid && state == IDLE && coin_type != 2'd3 && room;
    wire       to_box   = (coin_type == 2'd0) ? tube5  == TUBE_CAP[4:0] :
                          (coin_type == 2'd1) ? tube10 == TUBE_CAP[4:0] : tube20 == TUBE_CAP[4:0];

    // ---- can an amount be paid with the coins in the tubes? ---------------
    // Largest coin first. This finds a way whenever one exists, because every
    // coin value divides the next larger one (5 | 10 | 20).
    function payable(input [4:0] amount, input [4:0] n5, n10, n20);
        reg [4:0] r;
        begin
            r = amount;
            r = r - (({2'b0, r[4:2]} < n20 ? {2'b0, r[4:2]} : n20) << 2);
            r = r - (({1'b0, r[4:1]} < n10 ? {1'b0, r[4:1]} : n10) << 1);
            payable = r <= n5;
        end
    endfunction

    wire [4:0] price  = PRICE[item*5 +: 5];
    wire       enough = credit >= price;
    wire       change_ok = payable(credit - price, tube5, tube10, tube20);

    assign pay_valid = state == PAY && credit != 0;
    assign pay_type  = (credit >= 5'd4 && tube20 != 0) ? 2'd2 :
                       (credit >= 5'd2 && tube10 != 0) ? 2'd1 : 2'd0;
    wire       paid  = pay_valid && pay_ready;

    assign motor      = (state == VEND) ? {{N-1{1'b0}}, 1'b1} << item : {N{1'b0}};
    assign credit_o   = credit;
    assign svc_ready  = state == IDLE && credit == 0;
    assign exact_only = !(tube5 >= 5'd3 || (tube5 != 0 && tube10 != 0));   // 5, 10 and 15 rupees

    // ---- control and datapath ---------------------------------------------
    integer i;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            state <= IDLE; credit <= 0; item <= 0; timer <= 0; jam <= 0;
            tube5 <= 0; tube10 <= 0; tube20 <= 0; sales <= 0; box <= 0;
            coin_keep <= 1'b0; coin_return <= 1'b0; msg <= M_NONE;
            for (i = 0; i < N; i = i + 1) stock[i] <= 0;
        end else begin
            msg         <= M_NONE;
            coin_keep   <= take;
            coin_return <= coin_valid && !take;
            if (tick && timer != 6'h3f) timer <= timer + 1'b1;

            case (state)
                IDLE: begin
                    if (take) begin
                        credit <= credit + coin_val;
                        timer  <= 0;
                        if (to_box) box <= box + {11'd0, coin_val};
                        else case (coin_type)
                            2'd0:    tube5  <= tube5  + 1'b1;
                            2'd1:    tube10 <= tube10 + 1'b1;
                            default: tube20 <= tube20 + 1'b1;
                        endcase
                    end
                    // A coin in the same clock is already counted when the next state looks at credit.
                    if (cancel) state <= PAY;
                    else if (sel_valid) begin item <= sel_item; state <= CHECK; end
                    else if (!take && credit != 0 && timer >= IDLE_TICKS[5:0]) state <= PAY;

                    if (svc_wr && svc_ready && !coin_valid && !sel_valid) case (svc_addr)
                        3'd4: tube5  <= svc_data;
                        3'd5: tube10 <= svc_data;
                        3'd6: tube20 <= svc_data;
                        3'd7: ;
                        default: begin stock[svc_addr[IW-1:0]] <= svc_data; jam[svc_addr[IW-1:0]] <= 1'b0; end
                    endcase
                end
                CHECK: begin
                    timer <= 0;
                    state <= IDLE;
                    if (stock[item] == 0 || jam[item]) msg <= M_SOLD;
                    else if (!enough)                  msg <= M_MONEY;
                    else if (!change_ok)               msg <= M_CHANGE;
                    else                               state <= VEND;
                end
                VEND:
                    if (drop) begin                    // paid only when the item really fell
                        credit      <= credit - price;
                        sales       <= sales + {11'd0, price};
                        stock[item] <= stock[item] - 1'b1;
                        state       <= PAY;
                    end else if (timer >= VEND_TICKS[5:0]) begin
                        jam[item] <= 1'b1;             // full refund
                        state     <= PAY;
                    end
                PAY: begin
                    timer <= 0;
                    if (paid) begin
                        case (pay_type)
                            2'd0:    tube5  <= tube5  - 1'b1;
                            2'd1:    tube10 <= tube10 - 1'b1;
                            default: tube20 <= tube20 - 1'b1;
                        endcase
                        credit <= credit - (5'd1 << pay_type);
                    end else if (credit == 0) state <= IDLE;
                end
            endcase
        end
endmodule
`default_nettype wire
