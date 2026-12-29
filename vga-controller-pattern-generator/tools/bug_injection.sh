#!/bin/bash
# Puts one deliberate bug at a time into a copy of the RTL. Three checks look for it:
#   sim      tb_vga (built with Verilator, for speed)
#   monitor  real modes against edid-decode and numpy, only if sim found nothing
#   formal   proof of the timing generator, only for bugs in vga_timing.v
W=obj_dir/bugs; rm -rf $W; mkdir -p $W
caught=0; total=0
ONLY=$1                                # optional: run only the bugs whose description contains this text
bug() { # description, file, sed expression
  [[ "$1" == *"$ONLY"* ]] || return
  local d=$W/$total; total=$((total+1)); mkdir -p $d/rtl
  cp rtl/*.v $d/rtl/; sed -i "$3" $d/rtl/$2
  if cmp -s rtl/$2 $d/rtl/$2; then echo "BAD SED   $1"; return; fi
  if ! verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style --top-module tb_vga --Mdir $d/o $d/rtl/*.v tb/tb_vga.v > $d/log 2>&1; then echo "NO BUILD  $1"; return; fi
  local by=""
  timeout 120 $d/o/Vtb_vga +stop > $d/sim.log; grep -q "ALL TESTS PASSED" $d/sim.log || by="sim: $(grep -m1 ERR $d/sim.log | sed 's/.*t=[0-9]* *//')"
  if [ -z "$by" ]; then
    verilator --cc --exe --build -O3 -Wno-fatal --top-module vga_controller --Mdir $d/cap $d/rtl/*.v $PWD/tools/capture.cpp > $d/log 2>&1
    CAP=$d/cap/Vvga_controller python3 tools/check_monitor.py --no-image > $d/mon.log 2>&1 || by="monitor: $(grep -m1 ERR $d/mon.log | sed 's/.*\[ERR\] *//' | cut -c1-60)"
  fi
  if [ $2 = vga_timing.v ]; then bash tools/formal.sh $d/rtl > /dev/null || by="$by + formal"; fi
  if [ -n "$by" ]; then caught=$((caught+1)); printf "caught    %-58s %s\n" "$1" "$by"; else echo "MISSED    $1"; fi
  rm -rf $d/o $d/cap
}
bug "vsync changes at the start of the line, not with hsync"     vga_timing.v  's/if (h == hss) begin/if (line_end) begin/'
bug "hsync one clock too long"                                   vga_timing.v  "s/(h == hse)  hsync/(h == hse + 1'b1)  hsync/"
bug "one line too many"                                          vga_timing.v  "s/if (v == vtot) begin/if (v == vtot + 1'b1) begin/"
bug "last active line missing"                                   vga_timing.v  "s/if (v == vact) vde/if (v == vact - 1'b1) vde/"
bug "vsync never ends in a mode with a long pulse"               vga_timing.v  's/(v == vse) vsync/(v == vss + 2) vsync/'
bug "1440x900: vertical sync start wrong"                        vga_mode_rom.v "s/12'd903/12'd904/"
bug "1280x720: wrong sync polarity"                              vga_mode_rom.v "/74.250/s/2'b11/2'b00/"
bug "1920x1080: line 2 clocks short"                             vga_mode_rom.v "s/12'd2200/12'd2198/"
bug "settings applied in the middle of a frame"                  vga_config.v  's/apply  = pix_ce \&\& frame_end \&\& cfg_busy/apply  = pix_ce \&\& cfg_busy/'
bug "load in the apply clock is lost"                            vga_config.v  "s/end else if (apply)\$/end if (apply)/"
bug "illegal timing accepted: sync end = sync start"             vga_config.v  's/(he > hs)/(he >= hs)/'
bug "illegal timing accepted: 255 pixels wide"                   vga_config.v  "s/(ha\[11:8\] != 0)/(ha >= 12'd255)/"
bug "frame number not cleared by new settings"                   vga_config.v  '0,/cfg_busy   <= 1/{/osd <= sh_osd/!b};/osd <= sh_osd;/{n;d}'
bug "frame number: carry from 999 lost"                          vga_config.v  "s/frame_bcd\[15:12\] + 4'd1/frame_bcd[15:12]/"
bug "box turns one step too late"                                vga_pattern.v 's/>= {1.b0, room})/> {1'"'"'b0, room} + STEP[12:0])/'
bug "box one pixel too wide"                                     vga_pattern.v 's/{1.b0, x1} < bx_end/{1'"'"'b0, x1} <= bx_end/'
bug "ramp: level changes one pixel late"                         vga_pattern.v "s/lcar = !ldif\[12\]/lcar = !ldif[12] \&\& ldif != 0/"
# Not in the list: "remainder not cleared between lines". It changes nothing, because
# after a whole line the remainder is 256 * width mod width = 0. No test can see it.
bug "ramp: remainder thrown away at each new level"              vga_pattern.v "s/lcar ? ldif\[11:0\]/lcar ? 12'd0/"
bug "colour strips change after the wrong line"                  vga_pattern.v "s/sstep   <= 13'd4/sstep   <= 13'd5/"
bug "colour bars: red and green swapped"                         vga_pattern.v 's/{8{~level\[6\]}}, {8{~level\[7\]}}/{8{~level[7]}}, {8{~level[6]}}/'
bug "rings: centre one pixel off"                                vga_pattern.v "s/hinc  <= 12'd1 - /hinc  <= 12'd3 - /"
bug "noise: wrong polynomial tap"                                vga_pattern.v 's/pn\[22\] ^ pn\[17\]/pn[22] ^ pn[16]/'
bug "noise: not restarted in each frame"                         vga_pattern.v 's/^ *prbs    <= {23{1.b1}}; .*$//'
bug "border: last column missing"                                vga_pattern.v "s/ || last_x || last_y;/ || last_y;/"
bug "text: rows of a letter shifted by one"                      vga_text.v    "s/row1 <= y0\[3:1\]/row1 <= y0[3:1] + 3'd1/"
bug "text: pattern numbers from 10 shown wrong"                  vga_text.v    "s/pattern - 4'd10 : pattern/pattern - 4'd9 : pattern/"
bug "text: last character cut"                                   vga_text.v    "s/<= 8'd24/<= 8'd23/"
bug "text: typing error in the name of a mode"                   vga_text.v    "/3'd4: name/s/5'd2, 5'd4, AT/5'd4, 5'd2, AT/"
bug "stream: continues after an underflow"                       vga_stream_in.v 's/^                        run <= 1.b0;$/                        run <= run;/'
bug "stream: starts without a frame start"                       vga_stream_in.v 's/(sof ? q_user : (run/(sof ? 1'"'"'b1 : (run/'
bug "stream: rest of a broken frame is not thrown away"          vga_stream_in.v 's/((need \&\& ok) || drop)/(need \&\& ok)/'
bug "stream: wrong last is reported but not acted on"            vga_stream_in.v 's/!eof \&\& (q_last == eol)/!eof/'
bug "stream: ready only when empty, half speed"                  vga_stream_in.v 's/s_ready = !q_valid || take/s_ready = !q_valid/'
bug "stream: moves without pix_ce"                               vga_stream_in.v 's/take  = pix_ce \&\& /take  = /'
bug "hsync leaves one clock early"                               vga_controller.v 's/vga_hs <= hs_d\[2\]/vga_hs <= hs_d[1]/'
bug "colour not black in blanking"                               vga_controller.v "s/!de3 ? 24'd0 : //"
bug "sync idle level wrong in reset"                             vga_controller.v "s/vga_hs <= 1'b1;/vga_hs <= 1'b0;/"
echo "$caught of $total bugs caught"
[ $caught = $total ]
