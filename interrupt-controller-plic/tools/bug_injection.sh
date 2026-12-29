#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks
# that the testbench fails. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
bug() {   # number | description | file | original text | broken text
    local p="$W/$1" i; mkdir -p "$p"; cp -r rtl "$p/"
    python3 - "$p/rtl/$3" "$4" "$5" <<'P' || { echo "PATTERN NOT FOUND: $2" > "$p/res"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    if ! iverilog -g2012 -s tb_plic -o "$p/t.vvp" "$p"/rtl/*.v tb/plic_env.v tb/tb_plic.v 2>/dev/null; then echo "DOES NOT COMPILE: $2" > "$p/res"; return; fi
    echo "MISSED  $2" > "$p/res"
    for i in 0 2 4 7; do
        timeout 300 vvp "$p/t.vvp" +stop +only=$i +n=6000 2>&1 | grep -m1 "ERROR" > "$p/out"
        if [ -s "$p/out" ]; then
            printf 'CAUGHT  %-58s | %s\n' "$2" "$(sed 's/^ *ERROR *//; s/, t = .*)/)/; s/, addr.*)/)/' "$p/out" | tr -s ' ')" > "$p/res"
            break
        fi
    done
    rm -f "$p/t.vvp"
}
n=0
b() { n=$((n + 1)); bug "$(printf %02d $n)" "$@" & while [ "$(jobs -r | wc -l)" -ge "$(nproc)" ]; do wait -n; done; }
G=plic_gateway.v; S=plic_select.v; T=plic.v
b "gateway: new request while the last one is in service"     $G "idle = !pending && !busy" "idle = !pending"
b "gateway: completion also accepted while pending"           $G "else if (complete) busy <= 1'b0;" "else if (complete) begin busy <= 1'b0; pending <= 1'b0; end"
b "gateway: request disappears when the level line falls"     $G "else if (claim) pending <= 1'b0;" "else if (claim || (EDGE == 0 && !line)) pending <= 1'b0;"
b "gateway: claim does not clear pending"                     $G "else if (claim) pending <= 1'b0;" ""
b "gateway: claim does not start the service"                 $G "if (claim)         busy <= 1'b1;" "if (1'b0)          busy <= 1'b1;"
b "gateway: edge source works like a level source"            $G "rise = line && !line_q" "rise = line"
b "gateway: falling edge used"                                $G "rise = line && !line_q" "rise = !line && line_q"
b "gateway: edges while busy are lost"                        $G "else if (!take && rise && !(&waiting))" "else if (1'b0)"
b "gateway: edge counter overflows to 0"                      $G "!take && rise && !(&waiting)" "!take && rise"
b "gateway: edge counted twice when it starts a request"      $G "else if (!take && rise && !(&waiting))" "else if (rise && !(&waiting))"
b "gateway: counter not decremented"                          $G "waiting <= waiting - 1'b1" "waiting <= waiting"
b "tree: equal priorities, the highest ID wins"               $S "right = pr > pl" "right = pr >= pl && pr != 0"
b "tree: lowest priority wins"                                $S "right = pr > pl" "right = (pr != 0) && (pr < pl || pl == 0)"
b "tree: enable and pending ignored"                          $S "active[k] ? prio[PW*k +: PW] : {PW{1'b0}}" "prio[PW*k +: PW]"
b "tree: last source not connected"                           $S "k >= 1 && k <= NSRC" "k >= 1 && k < NSRC"
b "tree: ID not registered together with the priority"        $S "assign id = id_q" "assign id = ci"
b "claim: also blocked by the threshold"                      $T "& best_id[IDW*c +: IDW]" "& {IDW{eip[c]}} & best_id[IDW*c +: IDW]"
b "claim: always answers for context 0"                       $T "& best_id[IDW*c +: IDW]" "& best_id[0 +: IDW]"
b "claim: happens in the setup phase already"                 $T "access = psel && penable" "access = psel"
b "claim: a refused read claims too"                          $T "commit = access && pready && !bad" "commit = access && pready && (!bad || !pwrite)"
b "claim: no wait state after a change"                       $T "PIPE < 2" "PIPE < 3"
b "claim: wait state missing after an enable write"           $T "(in_pri || in_en)" "in_pri"
b "claim: wait one clock too long"                            $T "settle <= PIPE[1:0]" "settle <= PIPE[1:0] + 2'd1"
b "completion: disabled source accepted"                      $T " && ctx_en[g])" ")"
b "completion: enable bits of context 0 used"                 $T "& enable[(NSRC+1)*c +: NSRC+1]" "& enable[0 +: NSRC+1]"
b "completion: only the lower bits of the ID compared"        $T "pwdata == g[31:0]" "pwdata[IDW-1:0] == g[IDW-1:0]"
b "threshold: priority equal to the threshold interrupts"     $T "best_prio > thr" "(best_prio >= thr && best_prio != 0)"
b "threshold: shared by all contexts"                         $T "at_thr && cc_ctx == g[13:0]" "at_thr"
b "registers: source 0 can be enabled"                        $T "for (e = 1;" "for (e = 0;"
b "registers: priority of source 0 can be written"            $T "for (i = 1; i <= NSRC; i = i + 1)
                if (paddr[11:2] == i[9:0]) prio[" "for (i = 0; i <= NSRC; i = i + 1)
                if (paddr[11:2] == i[9:0]) prio["
b "registers: second word of enable bits missing"             $T "if (paddr[6:2] == e[9:5]) en[e]" "if (e < 32 && paddr[6:2] == 0) en[e]"
b "registers: enable context decoded wrongly"                 $T "paddr[20:7] - 14'd64" "{8'd0, paddr[12:7]}+14'd1"
b "registers: pending bits appear at reserved addresses too"     $T "paddr[11:7] == 5'd0 && " ""
b "bus: partial write accepted"                               $T "(pwrite && pstrb != 4'b1111)" "1'b0"
b "bus: misaligned address accepted"                          $T "(paddr[1:0] != 2'b00) || " ""
wait
cat "$W"/*/res
t=$(cat "$W"/*/res | wc -l); c=$(grep -c "^CAUGHT" <(cat "$W"/*/res))
echo "$c of $t bugs caught"; [ "$c" = "$t" ]
