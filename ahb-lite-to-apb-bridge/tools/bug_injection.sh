#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks
# that the testbench fails. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
bug() {   # number | description | file | original text | broken text
    local p="$W/$1" i; mkdir -p "$p/tb"; cp -r rtl "$p/"; cp tb/*.v "$p/tb/"; rm -f "$p/tb/tb_wave.v"
    python3 - "$p/rtl/$3" "$4" "$5" <<'P' || { echo "PATTERN NOT FOUND: $2" > "$p/res"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    if ! (cd "$p" && iverilog -g2012 -o t.vvp rtl/*.v tb/*.v 2>/dev/null); then echo "DOES NOT COMPILE: $2" > "$p/res"; return; fi
    echo "MISSED  $2" > "$p/res"
    for i in 0 1 2; do
        (cd "$p" && timeout 600 vvp t.vvp +stop +only=$i 2>&1 | grep -m1 "ERROR" > out)
        if [ -s "$p/out" ]; then
            printf 'CAUGHT  %-56s | %s\n' "$2" "$(sed 's/^ *ERROR *//; s/^bus rule: //; s/ ([ct][^(]*= .*//' "$p/out" | tr -s ' ')" > "$p/res"
            break
        fi
    done
    rm -f "$p/t.vvp"
}
n=0
b() { n=$((n + 1)); bug "$(printf %02d $n)" "$@" & while [ "$(jobs -r | wc -l)" -ge "$(nproc)" ]; do wait -n; done; }
H=ahb_slave_if.v; A=apb_master_if.v
b "AHB: address taken without looking at HREADY"           $H "accept = hsel && hready && htrans[1]" "accept = hsel && hreadyout && htrans[1]"
b "AHB: BUSY starts a transfer"                            $H "hready && htrans[1]" "hready && (htrans != 0)"
b "AHB: HSEL ignored"                                      $H "accept = hsel && hready" "accept = hready"
b "AHB: missing slave not detected"                        $H "no_slave   = ({1'b0, idx} >= NSLV[4:0])" "no_slave   = 1'b0"
b "AHB: 64-bit transfer accepted"                          $H "too_wide   = (hsize > 3'd2)" "too_wide   = 1'b0"
b "AHB: misaligned halfword accepted"                      $H "(hsize == 3'd1 && haddr[0]) || " ""
b "AHB: byte strobe ignores the address"                   $H "strb = 4'b0001 << haddr[1:0]" "strb = 4'b0001"
b "AHB: halfword strobes swapped"                          $H "haddr[1] ? 4'b1100 : 4'b0011" "haddr[1] ? 4'b0011 : 4'b1100"
b "AHB: PSTRB set for reads"                               $H "if (!hwrite) strb = 4'b0000;" ""
b "AHB: unaligned PADDR from the slot"                     $H "a_addr   <= {haddr[31:2], 2'b00}" "a_addr   <= haddr"
b "AHB: instruction bit of PPROT not inverted"             $H "{~hprot[0], 1'b0, hprot[1]}" "{hprot[0], 1'b0, hprot[1]}"
b "AHB: every write is posted"                             $H "PW && hwrite && hprot[2]" "PW && hwrite"
b "AHB: posting cannot be switched off"                    $H "PW && hwrite && hprot[2]" "hwrite && hprot[2]"
b "AHB: transfer sent twice"                               $H "if (issue)     a_issued <= 1'b1;" ""
b "AHB: fast read overtakes a waiting write"               $H "!hwrite && !bad && !req" "!hwrite && !bad"
b "AHB: fast read is sent twice"                           $H "a_issued <= bypass && can_load" "a_issued <= 1'b0"
b "AHB: fast read is lost if APB is busy"                  $H "a_issued <= bypass && can_load" "a_issued <= bypass"
b "AHB: ERROR lasts one cycle only"                        $H "hresp = r_err1 || r_err2" "hresp = r_err2"
b "AHB: PSLVERR ignored"                                   $H "done_err = fin && !fin_posted && fin_err" "done_err = 1'b0"
b "AHB: answer of a posted write goes to the next transfer" $H "(issue && a_posted) || (fin && !fin_posted && !fin_err)" "(issue && a_posted) || (fin && !fin_err)"
b "AHB: late error answered on the wrong transfer"         $H "done_err = fin && !fin_posted && fin_err" "done_err = fin && fin_err"
b "AHB: read data shown together with an ERROR"            $H "rd_now = (fin && !fin_posted && !fin_err)" "rd_now = (fin && !fin_posted)"
b "APB: PCLK enable ignored at the end of a transfer"      $A "fin        = pclken && penable" "fin        = penable"
b "APB: PCLK enable ignored at the start"                  $A "can_load   = pclken && (!busy || fin)" "can_load   = (!busy || fin)"
b "APB: setup phase shortened by a fast HCLK"              $A "else if (pclken) penable <= 1'b1;" "else penable <= 1'b1;"
b "APB: idle cycle between transfers"                      $A "pclken && (!busy || fin)" "pclken && (!busy || (fin && !start))"
b "APB: PENABLE stays high between transfers"              $A "penable <= 1'b0;
            psel" "psel"
b "APB: PREADY of any slave accepted"                      $A "|(psel & pready)" "|pready"
b "APB: PSLVERR of any slave accepted"                     $A "|(psel & pslverr)" "|pslverr"
b "APB: read data not selected"                            $A "& {32{psel[i]}}" ""
b "APB: address bus moves when idle"                       $A "if (start) begin                 // the bus keeps its value when idle
                paddr <= st_addr;" "paddr <= st_addr; if (start) begin
               "
b "APB: watchdog one cycle late"                           $A "LAST = TIMEOUT - 1" "LAST = TIMEOUT"
b "APB: watchdog does not restart"                         $A "(penable && !fin) ? cnt + 1'b1 : {CW{1'b0}}" "(penable && !fin) ? cnt + 1'b1 : cnt"
b "APB: timeout counts as success"                         $A "sel_ready ? sel_err : 1'b1" "sel_ready && sel_err"
b "APB: watchdog beats a slave that is just in time"       $A "sel_ready ? sel_err : 1'b1" "timed_out || sel_err"
b "APB: bwerr also set for normal transfers"               $A "late_err = fin && fin_err && posted" "late_err = fin && fin_err"
b "APB: bwerr keeps the last address"                      $A "if (!bwerr || bwerr_clr) bwerr_addr" "bwerr_addr"
b "APB: clear wins over a new error"                       $A "else if (late_err) begin" "else if (late_err && !bwerr_clr) begin"
wait
cat "$W"/*/res
t=$(cat "$W"/*/res | wc -l); c=$(grep -c "^CAUGHT" <(cat "$W"/*/res))
echo "$c of $t bugs caught"; [ "$c" = "$t" ]
