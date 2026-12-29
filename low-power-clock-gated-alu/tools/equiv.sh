#!/bin/bash
# Bounded proof: the low-power ALU gives the same outputs as the plain ALU for
# every input sequence, starting from reset. clk2fflogic turns clocks, latches
# and flops into one fast formal clock, so the clock gating itself is checked.
# W=4 keeps the multiplier small enough for the SAT solver.
cd "$(dirname "$0")/.."
T=$(mktemp -d); trap 'rm -rf $T' EXIT
cat > $T/miter.v <<'V'
module miter (input wire in_valid, out_ready, input wire [3:0] op, a, b, output wire bad);
    // fclk is the solver's time step: 2 steps per clk cycle. Reset for the first steps.
    (* gclk *) reg fclk;
    reg clk = 0; reg [2:0] t = 0;
    wire rst_n = (t == 3'd7);
    always @(posedge fclk) begin clk <= ~clk; if (t != 3'd7) t <= t + 1'b1; end
    // inputs change at the falling clock edge
    reg iv = 0, ord = 0; reg [3:0] o = 0, x = 0, y = 0;
    always @(posedge fclk) if (clk) begin iv <= in_valid & rst_n; ord <= out_ready; o <= op; x <= a; y <= b; end
    wire r0, r1, v0, v1, p0, p1; wire [3:0] q0, q1, f0, f1;
    lp_alu #(.W(4), .GATE(0), .ISO(0), .PG(0)) plain (.clk(clk), .rst_n(rst_n), .scan_en(1'b0), .in_valid(iv), .in_ready(r0),
        .op(o), .a(x), .b(y), .out_valid(v0), .out_ready(ord), .result(q0), .flags(f0), .sleep_en(1'b1), .mul_pwr_en(p0), .mul_pwr_ack(1'b1));
    lp_alu #(.W(4), .GATE(1), .ISO(`ISOV), .PG(0)) low (.clk(clk), .rst_n(rst_n), .scan_en(1'b0), .in_valid(iv), .in_ready(r1),
        .op(o), .a(x), .b(y), .out_valid(v1), .out_ready(ord), .result(q1), .flags(f1), .sleep_en(1'b1), .mul_pwr_en(p1), .mul_pwr_ack(1'b1));
    assign bad = rst_n & ((r0 != r1) | (v0 != v1) | (v0 & ({q0, f0} != {q1, f1})));
endmodule
V
STEPS=${STEPS:-28}
# run <rtl folder> <ISO>: prints "same", "different" or "error"
run() {
    yosys -q -l $T/log -p "read_verilog -formal -DISOV=$2 $1/*.v $T/miter.v; hierarchy -top miter; proc; setattr -mod -unset keep_hierarchy icg;
        flatten; opt -full; clk2fflogic; opt -full;
        sat -seq 1 -set-init-undef -set-def-inputs -prove bad 0 -maxsteps $STEPS -tempinduct-baseonly -tempinduct miter" > $T/out 2>&1
    if grep -q "ERROR" $T/log $T/out; then echo error
    elif grep -q "proved base case for $STEPS steps: SUCCESS" $T/log $T/out; then echo same
    elif grep -q "model found for base case: FAIL" $T/log $T/out; then echo different
    else echo error; fi
}
rc=0
for iso in 0 1 2; do
    r=$(run rtl $iso); [ $r = same ] || rc=1
    echo "GATE=1 ISO=$iso against the plain ALU, $STEPS steps ($(( (STEPS - 7) / 2 )) clock cycles after reset), all inputs: $r"
done
# (The bug must be in the gating. A bug in code that both variants share changes
# both sides, and an equivalence check cannot see it.)
# A proof that cannot fail proves nothing, so the same run must reject broken RTL.
mutant() {  # name, ISO, file, sed command
    rm -rf $T/m; cp -r rtl $T/m; sed -i "$4" $T/m/$3
    cmp -s rtl/$3 $T/m/$3 && { echo "mutant not applied: $1"; rc=1; return; }
    r=$(run $T/m $2); [ $r = different ] || rc=1
    echo "broken on purpose, $1: $r"
}
mutant "clock gate without a latch"        2 icg.v     's/if (!clk) en_lat/en_lat/'
mutant "gated bank loads in every cycle"  0 en_reg.v  's/\.en(en)/.en(1'"'b1"')/'
mutant "adder isolated with wrong select"  1 lp_alu.v  's/x & {BW{sel\[0\]}} : x/x \& {BW{sel[1]}} : x/'
exit $rc
