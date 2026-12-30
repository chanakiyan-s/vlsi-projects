#!/bin/bash
# Puts one deliberate bug at a time into a copy of the RTL. Three checks look for
# it: the testbench, the proofs and the structural checker. The testbench runs twice:
# "ideal" with perfect flops and wires, "model" with the synchroniser and wire model.
export LC_ALL=C
D=$(mktemp -d); trap 'rm -rf $D' EXIT
CHK="python3 tools/cdc_check.py --quiet --top cdc_lib_top --clock s_clk --clock d_clk --gray u_fifo2.wg --gray u_fifo2.rg --gray u_gray.g --gray u_event.sg --gray u_event.dg"
n=0; caught=0; only=0; wrong=0
sim() { # models? extra-args
  local m="$D/rtl/cdc_sync.v $D/rtl/cdc_net.v"; [ $1 = model ] && m="tb/cdc_sync_model.v tb/cdc_net_model.v"
  iverilog -g2012 -Ptb_cdc.ROUNDS=20 -s tb_cdc -s cdc_cfg -o $D/s.vvp $(ls $D/rtl/*.v | grep -v -e cdc_sync.v -e cdc_net.v) $m tb/cdc_cfg.v tb/stream_env.v tb/tb_cdc.v > $D/c.log 2>&1 || { echo "COMPILE ERROR"; cat $D/c.log; wrong=1; return; }
  local a=""; [ $1 = ideal ] && a=+plain
  timeout 300 vvp -n $D/s.vvp $a > $D/s.log 2>&1
  grep -q "ALL TESTS PASSED" $D/s.log && echo missed || echo CAUGHT
}
bug() { # description file sed-expression proof-kind or -
  n=$((n+1)); rm -rf $D/rtl; cp -r rtl $D/rtl; sed -i "$3" $D/rtl/$2
  if cmp -s rtl/$2 $D/rtl/$2; then echo "BUG $n NOT APPLIED: $1"; wrong=1; return; fi
  local i=$(sim ideal) m=$(sim model) f="-" c
  [ "$4" = - ] || { f=$(KINDS="$4" bash formal/prove.sh $D/rtl); if grep -q ERROR <<< "$f"; then echo "$f"; wrong=1; f=error; elif grep -q violated <<< "$f"; then f=CAUGHT; else f=missed; fi; }
  $CHK $D/rtl/*.v > $D/k.log 2>&1; c=missed; grep -q "violations: " $D/k.log && c=CAUGHT; grep -q "violations" $D/k.log || { c=error; wrong=1; cat $D/k.log; }
  printf "%2d  %-66s %-7s %-7s %-7s %-7s\n" $n "$1" $i $m $f $c
  [ $i$m$f$c = "${i//CAUGHT/x}${m//CAUGHT/x}${f//CAUGHT/x}${c//CAUGHT/x}" ] || caught=$((caught+1))
  [ $i = missed ] && [ $m = CAUGHT ] && only=$((only+1))
}
printf "    %-66s %-7s %-7s %-7s %-7s\n" "bug" ideal model proof struct
[ -z "$SKIP0" ] && { rm -rf $D/rtl; cp -r rtl $D/rtl; printf "    %-66s %-7s %-7s\n" "none (must be missed)" $(sim ideal) $(sim model); }
bug "hs4: source drops req after one cycle, without waiting for ack"       cdc_hs4.v   's/else if (ack_s)              req/else if (req)                req/' 0
bug "hs4: ready again before ack has returned to zero"                      cdc_hs4.v   's/s_ready = !req \&\& !ack_s/s_ready = !req/' 0
bug "hs4: data register keeps loading while a word is crossing"             cdc_hs4.v   's/if (s_valid \&\& s_ready) hold/if (s_valid) hold/' 0
bug "hs4: ack given although the output is still full"                      cdc_hs4.v   's/\&\& !ack \&\& (!d_valid || d_ready)/\&\& !ack/' 0
bug "hs4: req used in the destination without a synchroniser"               cdc_hs4.v   's/\.d(req), \.q(req_d)/.d(req), .q()/; s/wire take = req_d/assign req_d = req; wire take = req_d/' 0
bug "hs2: ack flips one cycle after req, before the word is taken"          cdc_hs2.v   's/if (take) ack <= req_d/ack <= req_d/' 1
bug "hs2: ready is always high"                                             cdc_hs2.v   's/s_ready = (req == ack_s)/s_ready = s_rst_n | ack_s/' 1
bug "hs2: ack returned without a synchroniser"                              cdc_hs2.v   's/\.d(ack), \.q(ack_s)/.d(ack), .q()/; s/assign s_ready/assign ack_s = ack; assign s_ready/' 1
bug "hs2: data captured one edge early, from the first synchroniser flop"   cdc_hs2.v   's/\.STAGES(STAGES)) u_req/.STAGES(STAGES-1+(STAGES==2))) u_req/; s/wire take = (req_d != ack)/reg rq1; always @(posedge d_clk or negedge d_rst_n) if (!d_rst_n) rq1 <= 0; else rq1 <= req; wire take = (rq1 != ack)/; s/ack <= req_d/ack <= rq1/' 1
bug "hs2: output word replaced while it waits for d_ready"                  cdc_hs2.v   's/ \&\& (!d_valid || d_ready);/;/' 1
bug "fifo2: binary pointers instead of Gray"                                cdc_fifo2.v 's/wg <= {wg\[0\], ~wg\[1\]}/wg <= wg + 2'"'"'d1/; s/rg <= {rg\[0\], ~rg\[1\]}/rg <= rg + 2'"'"'d1/; s/(wg != ~rg_s)/(wg != {~rg_s[1], rg_s[0]})/; s/\^wg/wg[0]/g; s/\^rg/rg[0]/' 2
bug "fifo2: full one word too late"                                         cdc_fifo2.v 's/(wg != ~rg_s)/(wg != {~rg_s[0], rg_s[1]})/' 2
bug "fifo2: full one word too early (slow, but no word is lost)"            cdc_fifo2.v 's/(wg != ~rg_s)/(wg == rg_s)/' 2
bug "fifo2: slots swapped on the read side"                                 cdc_fifo2.v 's/sel ? c1 : c0/sel ? c0 : c1/' 2
bug "pulse: level sampled by one flop only"                                 cdc_pulse.v 's/\.d(tgl), \.q(tgl_d)/.d(tgl), .q()/; s/    reg  tgl_q;/    reg tq; reg tgl_q; assign tgl_d = tq; always @(posedge d_clk or negedge d_rst_n) if (!d_rst_n) tq <= 0; else tq <= tgl;/' -
bug "pulse: pulse registered instead of toggled"                            cdc_pulse.v 's/tgl <= tgl ^ s_pulse/tgl <= s_pulse/' -
bug "pulse_fb: busy falls when the level leaves, not when it returns"       cdc_pulse_fb.v 's/s_busy = tgl ^ tgl_back/s_busy = 1'"'"'b0 \& tgl_back/' 3
bug "pulse_fb: feedback taken from the source side"                         cdc_pulse_fb.v 's/\.d(tgl_q), /.d(tgl), /' 3
bug "gray: conversion is wrong, two bits change at some steps"              cdc_gray.v  's/s_bin ^ (s_bin >> 1)/s_bin ^ (s_bin >> 2)/; s/\^(g_d >> i)/g_d[i] ^ ((i+2<W) ? g_d[(i+2)%W] : 1'"'"'b0) ^ ((i+4<W) ? g_d[(i+4)%W] : 1'"'"'b0) ^ ((i+6<W) ? g_d[(i+6)%W] : 1'"'"'b0)/' -
bug "gray: plain binary value sent across"                                  cdc_gray.v  's/s_bin ^ (s_bin >> 1)/s_bin/; s/\^(g_d >> i)/g_d[i]/' -
bug "gray: Gray value not registered, so the XOR gates can glitch"          cdc_gray.v  's/\.i(g), /.i(s_bin ^ (s_bin >> 1)), /' -
bug "event: limit ignored, more events than the counter can hold"           cdc_event.v 's/s_ready = (flight != .*/s_ready = s_rst_n | (\&flight);/' 4
bug "event: binary count sent across"                                       cdc_event.v 's/sg <= sb_n ^ (sb_n >> 1)/sg <= sb_n/; s/(sg_d != dg)/(sg_d != db)/' 4
bug "event: destination jumps to the new count and drops events"            cdc_event.v 's/if (more) begin db <= db_n; dg <= db_n ^ (db_n >> 1); end/if (more) begin dg <= sg_d; db <= db_n; end/' 4
bug "reset pair: each side reset on its own"                                cdc_reset_pair.v 's/u_s (\.clk(s_clk), \.arst_n(both_n)/u_s (.clk(s_clk), .arst_n(s_arst_n)/; s/u_d (\.clk(d_clk), \.arst_n(both_n)/u_d (.clk(d_clk), .arst_n(d_arst_n)/' "0 1 2 3 4"
bug "reset sync: reset needs a clock edge to assert"                        cdc_reset_sync.v 's/always @(posedge clk or negedge arst_n)/always @(posedge clk)/' -
echo
echo "$caught of $n bugs caught, $only of them only with the synchroniser and wire model"
[ $caught = $n ] && [ $wrong = 0 ] && echo "*** ALL BUGS CAUGHT ***" || echo "*** BUG INJECTION FAILED ***"
