#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks
# that the testbench fails. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
bug() {   # number | description | file | original text | broken text
    local p="$W/$1" i; mkdir -p "$p"; cp -r rtl tb "$p/"; rm -f "$p/tb/tb_perf.v" "$p/tb/tb_wave.v"
    python3 - "$p/rtl/$3" "$4" "$5" <<'P' || { echo "PATTERN NOT FOUND: $2" > "$p/res"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    if ! (cd "$p" && iverilog -g2012 -o t.vvp rtl/*.v tb/*.v 2>/dev/null); then echo "DOES NOT COMPILE: $2" > "$p/res"; return; fi
    echo "MISSED  $2" > "$p/res"
    for i in 0 5 2 7; do      # most bugs already show in the default configuration
        (cd "$p" && timeout 400 vvp t.vvp +stop +only=$i > out)
        if grep -q "ERROR" "$p/out"; then
            printf 'CAUGHT  %-58s | %s\n' "$2" "$(grep -m1 "ERROR" "$p/out" | sed 's/^ *ERROR *//; s/^bus rule: //; s/ (t = .*//')" > "$p/res"
            break
        fi
    done
    rm -f "$p/t.vvp"
}
n=0
b() { n=$((n + 1)); bug "$(printf %02d $n)" "$@" & while [ "$(jobs -r | wc -l)" -ge "$(nproc)" ]; do wait -n; done; }
M=dma_mm2s.v; S=dma_s2mm.v; R=dma_regs.v
b "MM2S: word count forgets the start offset"              $M " + {{(LEN_W+1-BW){1'b0}}, off}" ""
b "MM2S: bursts ignore the boundary"                       $M "room   = MAX_BURST[8:0] - idx" "room   = MAX_BURST[8:0]"
b "MM2S: ARLEN is the number of words"                     $M "m_arlen  <= burst_m1[7:0]" "m_arlen  <= burst[7:0]"
b "MM2S: buffer space is not reserved"                     $M "fits   = (fill <= (32'd1 << FIFO_AW))" "fits   = 1'b1"
b "MM2S: too many bursts in flight"                        $M "&& (n_out != MAX_OUT[OW-1:0])" ""
b "MM2S: request changes while it waits for ARREADY"       $M "run && (!m_arvalid || m_arready) && fits" "run && fits"
b "MM2S: stop bit does not stop new bursts"                $M "issue  = busy && run &&" "issue  = busy &&"
b "MM2S: last word is not flushed out"                     $M "fin   = (a_left <= B[LEN_W-1:0])" "fin   = (a_left <= B[LEN_W-1:0]) || (a_words == 1 && a_off != 0)"
b "MM2S: TKEEP always full"                                $M "fin ? ~({B{1'b1}} << a_left[BW:0]) : {B{1'b1}}" "{B{1'b1}}"
b "MM2S: TLAST after every transfer"                       $M "m_tlast <= fin && a_eop" "m_tlast <= fin"
b "MM2S: stream changes while it waits for TREADY"         $M "&& (!m_tvalid || m_tready);" ";"
b "MM2S: error of the first word is forgotten"             $M "a_err   <= a_err || f_err;" "a_err   <= a_err;"
b "MM2S: error of an earlier piece is not in TUSER"        $M "(pkt_err || err_now);
            a_left" "err_now;
            a_left"
b "MM2S: completion before the stream took the data"       $M "cpl_valid = m_tvalid && m_tready && o_fin" "cpl_valid = m_tready && o_fin && m_tvalid && !m_tlast || step && fin && a_eop"
b "S2MM: burst does not end at the boundary"               $S "close  = push && (fin || at_end)" "close  = push && (fin || bcnt == MAX_BURST - 1)"
b "S2MM: bytes that spill over are lost"                   $S "if (ends && spill) flush <= 1'b1;" ""
b "S2MM: old strobes stay for the next packet"             $S "flush     <= 1'b0;
                hold_strb <= 0;" "flush     <= 1'b0;"
b "S2MM: buffer size is ignored"                           $S "s_tlast || (beats == 1)" "s_tlast"
b "S2MM: takes data although the buffer is full"           $S "room = !f_full && !bq_full" "room = !bq_full"
b "S2MM: burst queue overflows"                            $S "room = !f_full && !bq_full" "room = !f_full"
b "S2MM: address changes while it waits for AWREADY"       $S "run && (!m_awvalid || m_awready)" "run"
b "S2MM: write data starts before the burst is complete"   $S "m_wvalid = (n_rel != 0)" "m_wvalid = (u_buf.wp != u_buf.rp)"
b "S2MM: completion does not wait for the last response"   $S "cpl_valid = b_hs && b_fin" "cpl_valid = w_hs && m_wlast && b_fin"
b "S2MM: only the last response is checked"                $S "cpl_err   = berr || m_bresp[1]" "cpl_err   = m_bresp[1]"
b "S2MM: error sticks to the next transfer"                $S "berr <= !b_fin && (berr || m_bresp[1])" "berr <= (berr || m_bresp[1])"
b "S2MM: a hole in TKEEP is not reported"                  $S "((s_tkeep & (s_tkeep + 1'b1)) != 0) ||" ""
b "S2MM: received length forgets the last beat"            $S "i_len = flush ? bytes  : bytes_n" "i_len = bytes"
b "REGS: AW and W must arrive together"                    $R "do_wr = aw_h && w_h" "do_wr = aw_h && (w_h || s_wvalid)"
b "REGS: too many commands are accepted"                   $R "start  = w_len && len_ok && (free != 0)" "start  = w_len && len_ok"
b "REGS: place is free before the completion is read"      $R "start}        - {{Q_AW{1'b0}}, take}" "start}        - {{Q_AW{1'b0}}, cpl_valid[c]}"
b "REGS: a transfer may run past the last address"         $R "&& !last[ADDR_W]" ""
b "REGS: interrupt ignores the threshold"                  $R "&& ({{(4-Q_AW){1'b0}}, done} >= {1'b0, thr})" ""
b "REGS: clearing one error bit clears both"               $R "(bad_cmd  && !(w_stat && wd[3]))" "(bad_cmd  && !w_stat)"
b "REGS: reading takes a completion of the other channel"  $R "(s_araddr[5] == c[0])
" "1'b1
"
wait
cat "$W"/*/res
echo "$(cat "$W"/*/res | grep -c CAUGHT) of $n bugs caught"
[ "$(cat "$W"/*/res | grep -c CAUGHT)" = "$n" ]
