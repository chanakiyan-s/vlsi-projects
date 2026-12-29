#!/bin/bash
# Puts one bug at a time into a temporary copy and runs both testbenches.
# Every bug must be caught.
cd "$(dirname "$0")/.."
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
total=0; caught=0
try() {   # name, file, old text, new text
    rm -rf "$T/w"; mkdir -p "$T/w/sim"; cp -r rtl tb netlist "$T/w"
    if ! python3 - "$T/w/$2" "$3" "$4" <<'P'
import sys
f, a, b = sys.argv[1:]
s = open(f).read()
if s.count(a) != 1: sys.exit(f"text found {s.count(a)} times: {a}")
open(f, "w").write(s.replace(a, b))
P
    then echo "SETUP ERROR: $1"; exit 1; fi
    total=$((total + 1))
    local by=""
    ( cd "$T/w" && iverilog -g2012 -Irtl -I. -o t.vvp rtl/{lbist_top,bist_ctrl,lfsr,misr,phase_shifter,scan_dff,scan_wrap_in}.v netlist/core_scan.v tb/tb_lbist.v \
        && iverilog -g2012 -Irtl -o u.vvp rtl/lfsr.v rtl/misr.v tb/tb_units.v ) || { echo "DOES NOT COMPILE: $1"; exit 1; }
    ( cd "$T/w" && timeout 100 vvp t.vvp +stop > t.log 2>&1; timeout 100 vvp u.vvp > u.log 2>&1 )
    grep -q "ALL TESTS PASSED" "$T/w/t.log" || by="chip test: $(grep -m1 ERROR "$T/w/t.log" | sed 's/.*[0-9]: *//')"
    grep -q "UNIT TESTS PASSED" "$T/w/u.log" || by="${by:+$by; }unit test"
    if [ -n "$by" ]; then caught=$((caught + 1)); printf 'caught  %-58s %s\n' "$1" "$by"
    else printf 'MISSED  %s\n' "$1"; fi
}
C=rtl/bist_ctrl.v; TOP=rtl/lbist_top.v; N=netlist/core_scan.v
try "first unload is not masked, X reaches the MISR"  $C   "(state == SHIFT) & ~first" "(state == SHIFT)"
try "scan enable stays high in the capture clock"     $C   "assign shift   = (state == SHIFT);" "assign shift   = (state == SHIFT) | (state == CAPTURE);"
try "one shift clock too few"                         $C   "LAST = LEN - 1" "LAST = LEN - 2"
try "one shift clock too many"                        $C   "LAST = LEN - 1" "LAST = LEN"
try "one pattern too few"                             $C   "(left == 16'd0)" "(left <= 16'd1)"
try "pattern count not sampled at start"              $C   "bitcnt <= 8'd0;
                    first  <= 1'b1;" "bitcnt <= 8'd0; left <= npat;
                    first  <= 1'b1;"
try "core is not reset after BIST"                    $C   "core_rst_n <= 1'b0;" "core_rst_n <= 1'b1;"
try "pass is always set"                              $C   "pass       <= sig_match;" "pass       <= 1'b1;"
try "done and pass keep the old result during a run"  $C   "done  <= 1'b0;
                    pass  <= 1'b0;" ""
try "start is accepted while a run is active"         $C   "INIT: begin" "INIT: if (start) state <= INIT; else begin"
try "MISR is not cleared"                             $TOP ".clr(init)" ".clr(1'b0)"
try "LFSR is not seeded again"                        $TOP ".load(init)" ".load(1'b0)"
try "LFSR also steps in the capture clock"            $TOP ".en(shift), .q(prpg)" ".en(bist_busy), .q(prpg)"
try "BIST can start in test mode"                     $TOP "bist_start & ~test_mode" "bist_start"
try "scan_en works in functional mode"                $TOP "(scan_en & test_mode)" "scan_en"
try "irq is not blocked during BIST"                  $TOP "c_irq & on" "c_irq"
try "pins are not blocked during BIST"                $TOP ".pin_block(bist_busy)" ".pin_block(1'b0)"
try "MISR sees only three of four chains"             $TOP ".d(so)" ".d({1'b0, so[2:0]})"
try "phase shifter: one tap wrong"                    rtl/phase_shifter.v "a00040" "a00020"
try "polynomial of the 24-bit LFSR: one term missing" rtl/poly.vh "24: prim_poly = 32'h00000087" "24: prim_poly = 32'h00000007"
try "polynomial of degree 13 is not primitive"        rtl/poly.vh "13: prim_poly = 32'h00000027" "13: prim_poly = 32'h00000003"
try "zero seed locks the LFSR"                        rtl/lfsr.v "(seed == {W{1'b0}}) ? ONE : seed" "seed"
try "MISR without feedback"                           rtl/misr.v "^ (P & {W{sig[W-1]}}) ^ din" "^ din"
try "MISR input overwrites instead of XOR"            rtl/misr.v ") ^ din;" ") | din;"
try "scan mux inputs swapped"                         rtl/scan_dff.v "se ? si : d" "se ? d : si"
try "wrapper drives the core from the pin in test"    rtl/scan_wrap_in.v "tm ? q : pin" "pin"
try "two neighbours in chain 1 connected wrongly"     $N   ".d(n228), .si(w_cmd_data_6)" ".d(n228), .si(acc_0)"
try "test point active in functional mode"            $N   "half_tpen = test_mode & cp_half" "half_tpen = cp_half"
try "scan stitching inverts one bit"                  $N   ".d(n366), .si(acc_4)" ".d(n366), .si(~acc_4)"
echo "$caught of $total bugs caught"
[ "$caught" = "$total" ]
