#!/bin/bash
# Puts one deliberate bug at a time into a temporary copy of the RTL and runs
# the short testbench on it. "func" says whether a result or handshake check
# failed ("hang": the run never finished), "power" whether a clock, isolation or power-sequence check failed.
cd "$(dirname "$0")/.."
T=$(mktemp -d); trap 'rm -rf $T' EXIT
caught=0; total=0; bad=0
bug() {     # description, file, old text, new text
    total=$((total+1)); d=$T/$total; mkdir -p $d; cp rtl/*.v $d/
    if ! python3 - "$d/$2" "$3" "$4" <<'P'
import sys
f, old, new = sys.argv[1:]; s = open(f).read()
sys.exit(1) if s.count(old) != 1 else open(f, "w").write(s.replace(old, new))
P
    then echo "NOT APPLIED: $1"; bad=1; return; fi
    iverilog -g2012 -Ptb_lp_alu.QUICK=1 -o $d/s.vvp $d/*.v tb/tb_lp_alu.v tb/alu_env.v tb/gclk_mon.v tb/pwr_switch.v 2>$d/cerr || { echo "DOES NOT COMPILE: $1"; bad=1; return; }
    timeout 300 vvp $d/s.vvp > $d/log
    f=-; p=-
    grep -qE "SUM. [1-9][0-9]* function" $d/log && f=yes
    grep -qE "SUM.* [1-9][0-9]* power" $d/log && p=yes
    grep -q TIMEOUT $d/log && f=hang
    if grep -q "ALL TESTS PASSED" $d/log; then r="MISSED"; else r="caught"; caught=$((caught+1)); fi
    printf "%-6s func %-4s power %-3s  %s\n" "$r" $f $p "$1"
    rm -rf $d
}
echo "--- arithmetic"
bug "SUB without the +1"                       alu_add.v   "+ {{W{1'b0}}, sub}" "+ {{W{1'b0}}, 1'b0}"
bug "SLT ignores overflow"                     alu_add.v   "(s[W-1] ^ ovf)" "s[W-1]"
bug "carry flag not cleared for compares"      alu_add.v   "s[W] & ~op[1]" "s[W]"
bug "SRA fills with zeros"                     alu_shift.v "(op == 2'd2) & a[W-1]" "1'b0"
bug "MULHSU treats b as signed"                alu_mul.v   "(op == 2'd2) & b[W-1]" "op[1] & b[W-1]"
echo "--- clock gating"
bug "clock gate without a latch"               icg.v       "if (!clk) en_lat" "en_lat"
bug "latch open in the wrong clock phase"      icg.v       "if (!clk)" "if (clk)"
bug "test_en not connected"                    icg.v       "en | test_en" "en"
bug "ICG always enabled"                       icg.v       "en | test_en" "1'b1"
bug "all banks load on every operation"        lp_alu.v    "{4{load}} & (4'b0001 << op[3:2])" "{4{load}}"
bug "bank enable forgets in_ready"             lp_alu.v    "{4{load}} & (4'b0001" "{4{in_valid}} & (4'b0001"
bug "result register loads during a stall"     lp_alu.v    ".en(s1_go)" ".en(v1)"
bug "result register clocked when idle"        lp_alu.v    ".en(s1_go)" ".en(s2_free)"
echo "--- operand isolation"
bug "AND isolation missing on the shifter"     lp_alu.v    "x & {BW{sel[2]}} : x" "x : x"
bug "AND isolation of the adder uses wrong select" lp_alu.v "x & {BW{sel[0]}} : x" "x & {BW{sel[1]}} : x"
echo "--- power gating"
bug "multiplier output not clamped"            lp_alu.v    "y_raw & {W{~iso}}" "y_raw"
bug "switch opened together with isolation"    mul_pwr_ctrl.v "ISOL = 3'b0_1_1" "ISOL = 3'b1_1_0"
bug "does not wait for the supply"             mul_pwr_ctrl.v "if (ack) state <= ON" "state <= ON"
bug "wakes before the old supply is gone"      mul_pwr_ctrl.v "if (!ack && need)" "if (need)"
bug "ack synchroniser resets to 0"             mul_pwr_ctrl.v "ack_s <= 2'b11" "ack_s <= 2'b00"
bug "sleeps with a multiply inside"            mul_pwr_ctrl.v "req | busy | ~sleep_en" "req | ~sleep_en"
bug "sleep_en ignored"                         mul_pwr_ctrl.v "req | busy | ~sleep_en" "req | busy"
bug "sleeps one cycle late"                    mul_pwr_ctrl.v "LAST = IDLE - 1" "LAST = IDLE"
bug "idle counter not cleared by activity"     mul_pwr_ctrl.v "if (need)             cnt <= {CW{1'b0}}" "if (need)             cnt <= cnt"
bug "never sleeps"                             mul_pwr_ctrl.v "state <= need ? ON : OFF" "state <= ON"
echo
echo "$caught of $total bugs caught"
[ $bad = 0 ] && [ $caught = $total ]
