#!/bin/bash
# Break a copy of the RTL in one place at a time. Every bug must be reported by
# the testbench. The first error ends a run (+stop). Unchanged RTL must pass, and
# an edit that does not change the file is an error of this script.
cd "$(dirname "$0")/.."
T=$(mktemp -d); trap 'rm -rf $T' EXIT
caught=0; total=0; missed=0
run() {     # compile and run both testbenches; prints the first failure line
    iverilog -g2012 -s tb_router -Ptb_router.PK=60 -o $T/r.vvp $T/rtl/*.v tb/router_env.v tb/tb_router.v 2>$T/err || { echo "COMPILE ERROR"; return; }
    timeout 400 vvp -n $T/r.vvp +stop | grep -m1 -E "ERR|FAILED" | sed -E 's/^ *\[ERR\] //; s/^/router test: /; s/, t=.*//' > $T/out
    if [ ! -s $T/out ]; then
        iverilog -g2012 -s tb_mesh -Ptb_mesh.PK=60 -Ptb_mesh.FIRST=8 -o $T/m.vvp $T/rtl/*.v tb/mesh_env.v tb/tb_mesh.v
        timeout 400 vvp -n $T/m.vvp +stop | grep -m1 -E "ERR|FAILED" | sed -E 's/^ *\[ERR\] //; s/^/mesh test: /; s/, t=.*//' > $T/out
    fi
    cat $T/out
}
bug() {     # name, file, sed expression
    rm -rf $T/rtl; cp -r rtl $T/rtl; sed -i -E "$3" $T/rtl/$2
    if cmp -s rtl/$2 $T/rtl/$2; then echo "SCRIPT ERROR: '$1' changed nothing"; missed=$((missed+1)); return; fi
    total=$((total+1)); r=$(run)
    if [ -n "$r" ] && [ "$r" != "COMPILE ERROR" ]; then caught=$((caught+1)); printf "caught  %-52s %s\n" "$1" "$r"
    else missed=$((missed+1)); printf "MISSED  %-52s %s\n" "$1" "$r"; fi
}
rm -rf $T/rtl; cp -r rtl $T/rtl; r=$(run); [ -z "$r" ] && echo "unchanged RTL passes" || { echo "unchanged RTL fails: $r"; exit 1; }

bug "FIFO: pointer wraps one slot late"            flit_fifo.v     's/LAST32 = DEPTH - 1/LAST32 = DEPTH/'
bug "FIFO: push and pop together lose a flit"      flit_fifo.v     "s/default: cnt <= cnt;/default: cnt <= (cnt == 0) ? cnt : cnt - 1'b1;/"
bug "arbiter: priority never moves"                rr_arb.v        's/if \(advance \&\& \(\|gnt\)\) mask <= .*/if (1'"'"'b0) mask <= mask;/'
bug "route: east and west swapped"                 route_compute.v 's/dst_x > my_x/dst_x < my_x/; t; s/wire w = dst_x < my_x/wire w = dst_x > my_x/'
bug "route: yx bit ignored"                        input_port.v    "s/\.yx\(f\[XW \+ YW\]\)/.yx(1'b0)/"
bug "route: Y move allowed before X is finished"   route_compute.v "s/: x_done;/: 1'b1;/"
bug "input: tail does not end the packet"          input_port.v    's/sa_pop\[v\] \&\& tail/1'"'"'b0/'
bug "input: every flit ends the packet"            input_port.v    's/sa_pop\[v\] \&\& tail/sa_pop[v]/'
bug "input: orphan flits are not dropped"          input_port.v    's/ne \&\& !active \&\& !head/1'"'"'b0/'
bug "input: no credit for a dropped flit"          input_port.v    's/in_credit\[v\] <= pop;/in_credit[v] <= sa_pop[v];/'
bug "output: one credit too many after reset"      output_port.v   's/D32 = D;/D32 = D + 1;/'
bug "output: one credit missing after reset"       output_port.v   's/D32 = D;/D32 = (D > 1) ? D - 1 : D;/'
bug "output: credits not checked"                  output_port.v   "s/= \(credit != 0\)/= 1'b1/"
bug "output: send and return together lose a credit" output_port.v 's/default: credit <= credit;/2'"'"'b11: credit <= credit - 1'"'"'b1; default: credit <= credit;/'
bug "output: VC never marked busy"                 output_port.v   "s/if \(take\[g\]\) +busy\[g\] <= 1'b1/if (take[g]) busy[g] <= 1'b0/"
bug "output: VC never released"                    output_port.v   "s/busy\[g\] <= 1'b0;\$/busy[g] <= busy[g] === 1'bx ? 1'b0 : busy[g];/"
bug "output: VC released by every flit"            output_port.v   's/flit_mux\[DW\+1\] \? send_vc/1'"'"'b1 ? send_vc/'
bug "output: VC number on the link always 0"       output_port.v   's/send_idx = send_idx \| i\[VCW-1:0\]/send_idx = send_idx/'
bug "output: YX packets use the XY half"           output_port.v   's/= win_yx \? free_yx : free_xy/= free_xy/'
bug "O1TURN: both kinds may use all VCs"           noc_router.v    's/\.SPLIT\(O1TURN\)/.SPLIT(0)/'
bug "switch: input may win although it lost"       noc_router.v    's/\& \{V\{in_won\[i\]\}\}/\& {V{|cand_vc[i*V +: V]}}/'
bug "switch: stage 1 looks at the credit of output 0" noc_router.v 's/has_credit\[o\*V \+: V\]\)\)/has_credit[0 +: V]))/'
bug "mesh: credit of the north link from wrong port" noc_mesh.v    's/(assign ifl\[N\*FW \+: FW\] = of\[J\*FW \+: FW\]; assign ocr\[N\*V \+: V\] = cr\[)J\*V/\1(J+1)*V/'
bug "mesh: east link takes flits from the wrong port" noc_mesh.v   's/localparam J = \(ME \+ 1\)\*5 \+ W;/localparam J = (ME + 1)*5 + E;/'
echo "$caught of $total bugs caught"
[ $missed = 0 ]
