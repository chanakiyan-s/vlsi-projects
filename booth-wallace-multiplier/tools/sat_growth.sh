#!/bin/bash
# Asks a SAT solver to prove that two multipliers with different structures are equal
# for all inputs, one operand size after another. Each extra bit makes it far harder.
# "damaged" is a check of the method: one constant is wrong, a difference must be found.
# Usage: make sat    default MAX=9 (largest operand size) and LIMIT=600 (seconds)
cd "$(dirname "$0")/.." || exit 1
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cat > "$T/miter.v" <<'V'
module miter #(parameter W = 4, BA = 0, TA = 0, BB = 1, TB = 1) (
    input [W-1:0] a, b, input sa, sb, output differ);
    wire [2*W-1:0] p, q;
    booth_wallace_mult #(.W(W), .BOOTH(BA), .TREE(TA), .PIPE(0)) x (.clk(1'b0), .rst_n(1'b1), .en(1'b1),
        .in_valid(1'b1), .a(a), .b(b), .a_signed(sa), .b_signed(sb), .c({(2*W){1'b0}}), .p(p));
    booth_wallace_mult #(.W(W), .BOOTH(BB), .TREE(TB), .PIPE(0)) y (.clk(1'b0), .rst_n(1'b1), .en(1'b1),
        .in_valid(1'b1), .a(a), .b(b), .a_signed(sa), .b_signed(sb), .c({(2*W){1'b0}}), .p(q));
    assign differ = p != q;
endmodule
V
prove() {   # title, width, BA TA BB TB
    yosys -q -p "read_verilog -sv $T/rtl/*.v $T/miter.v; chparam -set W $2 -set BA $3 -set TA $4 -set BB $5 -set TB $6 miter; synth -flatten -top miter; aigmap; write_blif $T/m.blif" || exit 1
    s=$(date +%s.%N)
    o=$(timeout "$LIMIT" yosys-abc -c "read_blif $T/m.blif; strash; print_stats; sat" 2>&1)
    e=$(date +%s.%N)
    case $o in *UNSATISFIABLE*) r="equal for all inputs";; *SATISFIABLE*) r="DIFFERENT";; *) r="no answer within $LIMIT s";; esac
    g=$(sed -n 's/.*and = *\([0-9]*\).*/\1/p' <<<"$o" | head -1)
    printf '%-40s W=%-2d %5s AND nodes  %-24s %8.2f s\n' "$1" "$2" "$g" "$r" "$(echo "$e - $s" | bc)"
}
LIMIT=${LIMIT:-600}
cp -r rtl "$T/rtl"
for w in $(seq 4 "${MAX:-9}"); do prove "AND linear = Booth Wallace" "$w" 0 0 1 1; done
for w in $(seq 4 "${MAX:-9}"); do prove "Booth Wallace = Booth Dadda" "$w" 1 1 1 2; done
sed -i "s/1'b1} << (W+1)/1'b1} << W/" "$T/rtl/pp_and.v"
prove "damaged: AND linear = Booth Wallace" 8 0 0 1 1
