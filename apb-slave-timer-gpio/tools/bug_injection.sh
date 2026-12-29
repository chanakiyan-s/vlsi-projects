#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks
# that the testbench fails. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
caught=0; total=0
bug() {   # description | file | original text | broken text
    total=$((total + 1))
    rm -rf "$W/p"; mkdir -p "$W/p/sim"; cp -r rtl tb "$W/p/"
    python3 - "$W/p/$2" "$3" "$4" <<'P' || { echo "PATTERN NOT FOUND: $1"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    if ! (cd "$W/p" && iverilog -g2012 -Irtl -o t.vvp rtl/*.v tb/*.v); then echo "DOES NOT COMPILE: $1"; return; fi
    out=$(cd "$W/p" && vvp t.vvp)
    if grep -q "TEST FAILED" <<<"$out"; then
        caught=$((caught + 1)); echo "CAUGHT  $1 | $(grep "TEST FAILED" <<<"$out" | tr -d '*')"
    else echo "MISSED  $1"; fi
}
bug "write strobe ignores PREADY"               rtl/apb_slave_if.v 'wire done = access && pready;' 'wire done = access;'
bug "write to a read-only register gives no PSLVERR" rtl/apb_timer_gpio.v ' || (pwrite && read_only)' ''
bug "unaligned addresses accepted"              rtl/apb_timer_gpio.v "(paddr[1:0] == 2'b00)" "1'b1"
bug "software clear beats timer expiry"         rtl/apb_timer.v 'expired <= expire ||
                               (expired && !(wr_sel[STAT] && wr_data[0] && wr_mask[0]));' 'expired <= (expire || expired) && !(wr_sel[STAT] && wr_data[0] && wr_mask[0]);'
bug "restart lost when it meets the auto-stop"  rtl/apb_timer.v '(!en || autostop)' '!en'
bug "expiry one count too early"                rtl/apb_timer.v "tick && (count == 32'd0)" "tick && (count <= 32'd1)"
bug "clear loses a GPIO event in the same clock" rtl/apb_gpio.v '(irq_stat & ~(ones & {N{wr_sel[STAT]}})) | event_now' '(irq_stat | event_now) & ~(ones & {N{wr_sel[STAT]}})'
bug "one-flop GPIO synchroniser"                rtl/apb_gpio.v 'sync <= meta;' 'sync <= pin_in;'
bug "byte strobes ignored by GPIO SET"          rtl/apb_gpio.v 'out      <= out |  ones;' 'out <= out | wr_data;'
echo "$caught of $total bugs caught"
[ "$caught" = "$total" ]
