#!/bin/bash
# Copies the project to a temporary folder, plants one bug per copy and checks
# that the testbench fails. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
total=0
bug() {   # description | file | original text | broken text
    total=$((total + 1)); local d="$W/$(printf %02d $total)"
    mkdir -p "$d/sim"; cp -r rtl tb "$d/"; echo "$1" > "$d/name"
    python3 - "$d/$2" "$3" "$4" <<'P' || { echo "PATTERN NOT FOUND" > "$d/out"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    sed -i '/\$dump/d' "$d"/tb/tb_i2c_master.v
    (cd "$d" && iverilog -g2012 -o t.vvp rtl/*.v tb/*.v && vvp t.vvp) > "$d/out" 2>&1 &
    while [ "$(jobs -rp | wc -l)" -ge "$(nproc)" ]; do wait -n; done
}
M=rtl/i2c_master.v
bug "arbitration never checked"                 $M 'my_bit && tx[8] && !sda' "1'b0"
bug "NACK bit not included in arbitration"      $M ": (bit_n == 4'd8);" ": 1'b0;"
bug "slave ACK mistaken for lost arbitration"   $M "(bit_n != 4'd8) :" "1'b1 :"
bug "clock stretching ignored"                  $M 'if (scl) begin
                    go(P_HIGH);' "if (1'b1) begin
                    go(P_HIGH);"
bug "repeated-START setup uses the short time"  $M '(seg == SEG_RESTART || seg == SEG_REC) ? low24 : high24' 'high24'
bug "SDA moves together with SCL (no hold)"     $M 'cnt1 >= (low24 >> 2)' "1'b1"
bug "NACK forgotten when STOP follows"          $M 'let_go(rsp_status)' 'let_go(ST_OK)'
bug "last byte of a read is ACKed"              $M "{8'hFF, cmd_nack}" "{8'hFF, 1'b0}"
bug "STOP does not check that SDA rises"        $M 'if (scl && sda)            let_go' "if (1'b1)            let_go"
bug "timeout keeps SCL and SDA pulled"          $M 'else if (timed_out) let_go(ST_TIMEOUT);
            P_HIGH' 'else if (timed_out) finish(ST_TIMEOUT);
            P_HIGH'
bug "recovery sends only 8 clocks"              $M "else if (bit_n == 4'd8) let_go(ST_STUCK)" "else if (bit_n == 4'd7) let_go(ST_STUCK)"
bug "glitch filter removed"                     rtl/i2c_filter.v 'cnt == LAST' "cnt == 4'd0"
bug "START ignores a busy bus"                  rtl/i2c_bus_monitor.v '!busy && ' ''
bug "bus-free time not waited for"              rtl/i2c_bus_monitor.v "(high_cnt >= {8'd0, t_buf})" 'scl && sda'
wait
caught=0
for d in "$W"/[0-9]*; do
    n=$(<"$d/name")
    if grep -q "TEST FAILED" "$d/out"; then
        caught=$((caught + 1)); echo "CAUGHT  $n | first: $(grep -m1 -E 'ERR|TIMING|FAILED' "$d/out" | sed 's/^ *//')"
    else echo "MISSED  $n | $(tail -1 "$d/out")"; fi
done
echo "$caught of $total bugs caught"
[ "$caught" = "$total" ]
