#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks
# that a testbench fails. Usage: make bugs   (your RTL is never touched)
# ONLY="half divider" bash tools/bug_injection.sh   runs only the bugs with that text
cd "$(dirname "$0")/.." || exit 1
ROOT=$PWD; W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
run() {   # folder, testbench, sources
    local p="$1" t="$2"; shift 2
    (cd "$p" && iverilog -g2012 -s "$t" -o "$t.vvp" "$@" 2> cerr) || { echo "DOES NOT COMPILE"; return; }
    (cd "$p" && timeout 400 vvp -n "$t.vvp" 2>&1 | grep -m1 "ERROR\|FAILED")
    [ "${PIPESTATUS[0]}" = 124 ] && echo "ERROR hangs"
}
bug() {   # number | testbench | description | file | original text | broken text
    local p="$W/$1" t="$2" r; mkdir -p "$p/tb"; cp -r rtl "$p/"; cp tb/*.v "$p/tb/"
    python3 - "$p/rtl/$4" "$5" "$6" <<'P' || { echo "PATTERN NOT FOUND: $3" > "$p/res"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    local J="$(cd rtl; ls *.v | grep -v sync_2ff | sed 's#^#rtl/#') tb/sync_2ff_jitter.v"
    case $t in
        div) r=$(run "$p" tb_clkdiv $J tb/tb_clkdiv.v);;
        mux) r=$(run "$p" tb_clkmux $J tb/tb_clkmux.v tb/clkmux_checker.v tb/clk_src.v);;
        gen) r=$(run "$p" tb_clkgen $J tb/tb_clkgen.v tb/clk_src.v);;
        gl)  (cd "$p" && mkdir synth && bash "$ROOT/tools/netlist.sh" rtl synth/n.v 2>/dev/null)
             r=$(run "$p" tb_clkgen -DGL synth/n.v tb/gl_cells.v tb/tb_clkgen.v tb/clk_src.v);;
    esac
    case "$r" in
        "") echo "MISSED  $3";;
        *COMPILE*) echo "DOES NOT COMPILE: $3";;
        *) printf 'CAUGHT  %-60s | %s\n' "$3" "$(echo "$r" | sed 's/^ *ERROR *//; s/W=[0-9]* FW=[0-9]* //; s/t=[0-9]*: //')";;
    esac > "$p/res"
}
n=0
b() { [[ "$2" == *"$ONLY"* ]] || return; n=$((n + 1)); bug "$(printf %02d $n)" "$@" & while [ "$(jobs -r | wc -l)" -ge "$(nproc)" ]; do wait -n; done; }
D=clkdiv.v; H=clkdiv_half.v; C=clkmux2.v; M=clkmux_safe.v; X=clkmux_ch.v; T=clkgen_top.v; G=clk_cells.v
b div "divider: neg flop also used for even ratios"              $D "neg <= pos && odd" "neg <= pos"
b div "divider: odd ratios without the neg flop"                 $D "neg <= pos && odd" "neg <= 1'b0"
b div "divider: neg flop on the rising edge"                     $D "always @(negedge clk or negedge rst_n)" "always @(posedge clk or negedge rst_n)"
b div "divider: new ratio starts at once, not at the boundary"   $D "wire          wrap   = run && (rem == 0);" "wire          wrap   = run && (rem == 0 || div_busy);"
b div "divider: phase not cleared by a new ratio"                $D "div_busy ? {FW{1'b0}} : acc" "acc"
b div "divider: carry of the fraction lost"                      $D "{{W{1'b0}}, carry};" "0;"
b div "divider: load during a boundary is lost"                  $D "if (div_load) begin " "if (div_load && !wrap) begin "
b div "divider: ratio 1 also bypasses in 1.5 mode"               $D "one_n  = !stop && (len_n == 1)" "one_n  = !stop && (u_int == 1)"
b div "divider: ratio 0 runs like ratio 1"                       $D "wire          stop   = (u_int == 0);" "wire          stop   = 1'b0;"
b div "divider: high time one clock too long"                    $D "if (rem == lo) pos" "if (rem == lo - 1) pos"
b div "divider: high time rounded up for odd ratios"             $D "+ {{W{1'b0}}, len_n[0]};" ";"
b div "divider: bypass gate is a plain AND"                      $G "if (!clk) en_l = en" "en_l = en"
b div "divider: tick also while stopped"                         $D "tick <= wrap && !stop" "tick <= wrap"
b div "half divider: second pulse on the rising edge"            $H "always @(negedge clk" "always @(posedge clk"
b div "half divider: second pulse one clock late"                $H "MID = (M - 1) / 2" "MID = (M + 1) / 2"
b mux "classic mux: no look at the other side"                   $C ".d( sel && !en0)" ".d( sel)"
b mux "classic mux: enable on the rising edge"                   $C "always @(negedge clk0 or" "always @(posedge clk0 or"
b mux "safe mux: enable on the rising edge"                      $X "always @(negedge clk or" "always @(posedge clk or"
b mux "safe mux: new clock on before the old one is off"         $M "if (!my_ack || expired) begin" "begin"
b mux "safe mux: no timeout when leaving a clock"                $M "if (!my_ack || expired) begin" "if (!my_ack) begin"
b mux "safe mux: no timeout when choosing a clock"               $M "else if (expired) begin" "else if (1'b0) begin"
b mux "safe mux: timeout far too short"                          $M "expired = (tmr == TL[TW-1:0])" "expired = (tmr == 3)"
b mux "safe mux: stopped channel not put in reset"               $M "                    ch_rst_n   <= 0;" ""
b mux "safe mux: channel reset does not clear the enable"        $X "if (!rst_n) en <= 1'b0;" "if (!rst_n) en <= en;"
b mux "safe mux: sel >= N not refused"                           $M "OFF: if (sel_ok)" "OFF: if (1'b1)"
b mux "safe mux: sel copied during a switch"                     $M "                    req <= one << active;" "                    req <= one << sel;"
b mux "safe mux: ready too early"                                $M "ready = (st == ON)" "ready = (st == ON || st == WAIT_ON)"
b mux "safe mux: forced_off never set"                           $M "forced_off <= my_ack;" "forced_off <= 1'b0;"
b mux "safe mux: stuck after no_clock"                           $M "default: if (sel != active) begin" "default: if (1'b0) begin"
b gen "clock generator: gate is a plain AND"                     $T "icg        u_icg  (.clk(clk_div), .en(gate_s), .gclk(clk_o));" "clk_and2 u_icg (.a(clk_div), .b(gate_en), .y(clk_o));"
b gen "clock generator: ratio data not held for the crossing"    $T ".div_int(h_int), .div_frac(h_frac)" ".div_int(div_int), .div_frac(div_frac)"
b gen "clock generator: answer before the ratio is in use"       $T "if (!load && !div_busy) ack_t" "if (!load) ack_t"
b gl  "gates: clock OR input from a comparator, not from a flop" $D ".a({byp, neg, pos})" ".a({byp, neg, (lo != 0) && (rem >= lo)})"
wait
cat "$W"/*/res
echo "$(cat "$W"/*/res | grep -c CAUGHT) of $n bugs caught"
