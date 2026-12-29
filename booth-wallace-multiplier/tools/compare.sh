#!/bin/bash
# Size and logic depth of every architecture, without pipeline registers, mapped to
# 2-input gates, in two ways. An XOR counts as one gate. depth = longest chain of gates from input
# to output. The last line of each width is a plain "a * b" left to Yosys.
# Usage: make compare    (WIDTHS="64" make compare also works, but is very slow)
cd "$(dirname "$0")/.." || exit 1
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cat > "$T/star.v" <<'V'
module star #(parameter W = 16) (input [W-1:0] a, b, input a_signed, b_signed, output [2*W-1:0] p);
    wire signed [W:0] x = {a_signed & a[W-1], a}, y = {b_signed & b[W-1], b};
    wire signed [2*W+1:0] r = x * y;
    assign p = r[2*W-1:0];
endmodule
V
one() {     # ABC options, top, extra parameters
    yosys -p "read_verilog -sv rtl/*.v $T/star.v; chparam $3 $2" -p "synth -noabc -flatten -top $2" \
          -p "abc -g AND,OR,XOR $1" -p "opt_clean; stat; ltp -noff" 2>&1 |
    awk '/Number of cells/{c=$4} /length=/{match($0,/length=[0-9]+/); d=substr($0,RSTART+7,RLENGTH-7)} END{printf "%6d %6d", c, d}'
}
# small: the default ABC script, saves gates and makes the last adder slow.
# fast:  keeps the fast carry tree that Yosys builds for the last adder
run() { echo "$(one "" "$@") | $(one "-script +strash;map" "$@")"; }
printf '%28s %13s | %13s\n' "" small fast
printf '%-5s %-6s %-8s %5s %6s %6s | %6s %6s\n' W rows tree rows gates depth gates depth
for w in ${WIDTHS:-8 16 32}; do
    for b in 0 1; do for t in 0 1 2; do
        n=$([ $b = 1 ] && echo $((w/2 + 1 + w%2)) || echo $((w + 1)))
        r=$(run booth_wallace_mult "-set W $w -set BOOTH $b -set TREE $t -set PIPE 0")
        set -- AND Booth; bn=${*:$((b+1)):1}; set -- linear Wallace Dadda; tn=${*:$((t+1)):1}
        printf '%-5s %-6s %-8s %5d %s\n' "$w" "$bn" "$tn" "$n" "$r"
    done; done
    printf '%-5s %-6s %-8s %5s %s\n' "$w" "a * b" "(Yosys)" - "$(run star "-set W $w")"
done
