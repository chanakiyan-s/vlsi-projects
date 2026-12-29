#!/bin/bash
# Copy the design, damage one line, and check that the testbench complains.
cd "$(dirname "$0")/.."
root=$PWD; tmp=$(mktemp -d); caught=0; total=0
try() {  # file, sed expression, description
  local n=$1; total=$((total+1)); local d=$tmp/$total
  mkdir -p $d/sim; cp -r $root/rtl $root/tb $d/
  sed -i "$2" $d/rtl/$n
  if cmp -s $d/rtl/$n $root/rtl/$n; then echo "BUG $total NOT APPLIED: $3"; return; fi
  if ! (cd $d; iverilog -g2012 -Irtl -o t.vvp rtl/*.v tb/*.v 2> c.log); then echo "BUG $total DOES NOT COMPILE: $3"; return; fi
  (cd $d; timeout 400 vvp t.vvp +stop > out.log 2>&1)
  if grep -q "ALL TESTS PASSED" $d/out.log; then echo "MISSED  $total. $3"
  else caught=$((caught+1)); echo "caught  $total. $3 -> $(grep -m1 -o '\[ERR\].*' $d/out.log | sed 's/, t=.*//; s/ d=.*//' || true)"; fi
  rm -rf $d
}
M=ecc_mem.v
bugs() {
try ecc_tables.vh "0,/7'h07/s//7'h70/"                               "table: two equal Hsiao columns"
try ecc_tables.vh "0,/8'h07/s//8'h0f/"                               "table: a column with even weight"
try ecc_cols.vh "s/= ~^pos/= ^pos/"                                   "Hamming: overall parity ignores the check bits"
try ecc_dec.v "s/assign ce = |flip || check_bit/assign ce = |flip/"   "error in a check bit called uncorrectable"
try ecc_dec.v "s/assign ce = .*/assign ce = ^synd;/"                  "odd syndrome without a column accepted as correctable"
try ecc_dec.v "s/assign ue = .*/assign ue = synd != 0 \&\& ^synd == 0;/" "triple error without a column goes unnoticed"
try $M "s/\.d({s1_addr, ram_q/.d({ram_addr, ram_q/"                   "check uses the address of the next request"
try $M "s/assign addr_err = |flip.*/assign addr_err = 1'b0;/"         "wrong row reported as a corrected error"
try $M "s/(s2_ce \&\& !newer)/s2_ce/"                                 "repair overwrites newer data"
try $M "s/s1_full \&\& s1_addr == s2_addr) ||/s1_full \&\& s1_addr == s2_addr);/; s/^ *(acc_wr \&\& req_addr == s2_addr);//" "race check misses the second clock"
try $M "s/wire newer = (s1_valid .*/wire newer = (1'b0) ||/"          "race check misses the first clock"
try $M "s/s1_we \&\& s1_full \&\& s1_addr == s2_addr/s1_addr == s2_addr/" "a second read cancels the repair"
try $M "s/s2_rmw ? !s2_ue : (/s2_rmw ? 1'b1 : (/"                     "partial write hides a double error"
try $M "s/merged = fixed;/merged = s2_rdata;/"                        "partial write merges into uncorrected data"
try $M "s/if (s2_we \&\& s2_wstrb\[b\])/if (s2_wstrb[b])/"            "repair after a read picks up bus data"
try $M "s/ \&\& !rmw_busy \&\& !force_slot/ \&\& !force_slot/"        "bus not blocked during a partial write"
try $M "s/run \&\& !wb_valid \&\& !rmw_busy \&\& !acc/run \&\& !wb_valid \&\& !acc/" "scrubber reads during a partial write"
try $M "s/assign req_ready = run \&\& !wb_valid/assign req_ready = run/" "request accepted while a repair uses the port"
try $M "s/run       <= \&init_addr/run <= init_addr == {AW{1'b1}} - 1'b1/" "last row not initialised"
try $M "s/rsp_valid <= s2_valid \&\& !s2_scrub/rsp_valid <= s2_valid/" "scrub reads answer on the user port"
try $M "s/else if (user_wr)  inj_q <= 0/else if (1'b0) inj_q <= 0/"   "injection mask stays armed"
try $M "s/(user_wr ? inj_q/(acc_wr ? inj_q/"                          "injection skips partial writes"
try $M "s/wire s2_read = s2_valid \&\& .*/wire s2_read = s2_valid;/"  "full writes are checked like reads"
try ecc_log.v "s/ce \&\& !(\&ce_base)/ce/"                            "error counter wraps around"
try ecc_log.v "s/|| (ue \&\& !have_ue)//"                             "uncorrectable error does not replace the log"
try ecc_log.v "s/wire            have    = .*/wire have = log_valid;/" "error in the clock of a clear is lost"
try ecc_log.v "s/ce_count >= ce_limit/ce_count > ce_limit/"           "interrupt one error late"
try ecc_scrub.v "s/force_slot <= 1'b1/force_slot <= 1'b0/"            "scrubber starves on a busy bus"
try ecc_scrub.v "s/if (go) addr <= addr + 1'b1/if (go) addr <= addr + 2'd2/" "scrubber skips every second row"
}
bugs
echo "$caught of $total bugs caught"
rm -rf $tmp
[ $caught = $total ]
