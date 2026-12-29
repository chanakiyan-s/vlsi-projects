#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks
# that the testbench fails. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
bug() {   # number | description | file | original text | broken text
    local p="$W/$1"; mkdir -p "$p/sim"; cp -r rtl tb "$p/"; rm "$p/tb/tb_perf.v"
    python3 - "$p/rtl/$3" "$4" "$5" <<'P' || { echo "PATTERN NOT FOUND: $2" > "$p/res"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    if ! (cd "$p" && iverilog -g2012 -o t.vvp rtl/*.v tb/*.v 2>/dev/null); then echo "DOES NOT COMPILE: $2" > "$p/res"; return; fi
    (cd "$p" && timeout 400 vvp t.vvp +quick > out)
    if grep -q "TEST FAILED" "$p/out"; then
        printf 'CAUGHT  %-52s | %s\n' "$2" "$(grep -m1 "ERROR" "$p/out" | sed 's/^ *ERROR *//; s/ (t = .*//')" > "$p/res"
    else echo "MISSED  $2" > "$p/res"; fi
    rm -f "$p/t.vvp"
}
n=0
b() { n=$((n + 1)); bug "$(printf %02d $n)" "$@" & while [ "$(jobs -r | wc -l)" -ge "$(nproc)" ]; do wait -n; done; }
C=sdram_ctrl.v; B=sdram_bank.v; I=sdram_init.v; R=sdram_refresh.v; Q=sdram_queue.v; D=sdram_data.v
b "times are rounded down instead of up"               $C "(ps + CLK_PS - 1) / CLK_PS" "ps / CLK_PS"
b "tRCD one clock short"                               $B "L_RCD = T_RCD - 1" "L_RCD = (T_RCD > 1) ? T_RCD - 2 : 0"
b "tRAS forgotten"                                     $B "c_pre <= L_RAS[CW-1:0];" ""
b "tRC forgotten"                                      $B "max(dec(c_act), L_RC[CW-1:0])" "dec(c_act)"
b "tRRD forgotten"                                     $C "do_act ? W_RRD[3:0]" "do_act ? 4'd0"
b "tWR: the chip gets no time to store the last word"  $B "BL - 1 + T_WR;" "BL;"
b "PRECHARGE cuts off a read burst"                    $B "c_pre <= max(dec(c_pre), L_RDP[CW-1:0]);" ""
b "a write shortens an older, longer wait"             $B "c_pre <= max(dec(c_pre), L_WRP[CW-1:0]);" "c_pre <= L_WRP[CW-1:0];"
b "auto precharge ignores tRAS"                        $B "(AUTO_PRE == 0 || c_pre <= N_RDP[CW-1:0])" "1'b1"
b "no empty clock between read and write data"         $C "W_RD_WR = CL + BL;" "W_RD_WR = CL + BL - 1;"
b "tRFC one clock short"                               $B "L_RFC = T_RFC - 1;" "L_RFC = T_RFC - 2;"
b "refresh does not wait for tRP"                      $C "(b_open == 0) && (&b_act_ok)" "(b_open == 0)"
b "refresh interval twice as long"                     $R "C_REFI = T_REFI - 1" "C_REFI = 2*T_REFI - 1"
b "a refresh is lost when a new one falls due"         $R "debt + {3'b0, tick} - {3'b0, done_one}" "done_one ? debt - 4'd1 : debt + {3'b0, tick}"
b "refresh waits forever for an idle moment"           $C "else if (urgent || (debt" "else if ((debt"
b "refresh drops the postponed ones"                   $C "ref_mode <= (debt > 4'd1);" "ref_mode <= 1'b0;"
b "row is not compared"                                $C " && (b_row[h_ba] == e_row[0]);" ";"
b "look-ahead steals a bank an older request needs"    $C "wire mine = q_valid[i] && (clash == 0);" "wire mine = q_valid[i];"
b "look-ahead works on empty queue places"             $C "wire mine = q_valid[i] && (clash == 0);" "wire mine = (clash == 0);"
b "read captured one clock early"                      $D "cap  = pipe[CL]" "cap  = pipe[CL-1]"
b "write mask has the wrong polarity"                  $D "dqm <= ~msh[MW-1:0];" "dqm <= msh[MW-1:0];"
b "DQM stays high after a write"                       $D "dqm <= {MW{quiet}};" "dqm <= dqm;"
b "power-up sends only one refresh"                    $I "refs <= C_NREF[3:0];" "refs <= 4'd0;"
b "power-up does not wait"                             $I "C_INIT = T_INIT - 1" "C_INIT = T_INIT / 2"
b "mode register: burst length code off by one"        $C "BL_CODE = LB," "BL_CODE = LB + 1,"
b "A10 low: only one bank is precharged"               $C "(do_pall || i_pre) ? A10" "(i_pre) ? A10"
b "bank and row bits swapped in map 1"                 $C ": full[COL_W+ROW_W +: BA_W];" ": full[COL_W +: BA_W];"
b "queue overwrites an entry while it shifts"          $Q "pop ? (valid >> 1) : valid;" "valid;"
wait
cat "$W"/*/res
echo "$(cat "$W"/*/res | grep -c CAUGHT) of $n bugs caught"
[ "$(cat "$W"/*/res | grep -c CAUGHT)" = "$n" ]
