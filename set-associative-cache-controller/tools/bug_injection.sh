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
    (cd "$d" && iverilog -g2012 -DRAM_COLLISION_X -o t.vvp rtl/*.v tb/*.v && vvp t.vvp +nodump +stop) > "$d/out" 2>&1 &
    while [ "$(jobs -rp | wc -l)" -ge "$(nproc)" ]; do wait -n; done
}
C=rtl/cache_controller.v
bug "no forwarding after a write hit"            $C 'if (fwd_be[b] && fwd_way == hit_way)' "if (1'b0)"
bug "forwarding ignores the way"                 $C 'fwd_be[b] && fwd_way == hit_way' 'fwd_be[b]'
bug "forwarding ignores the word"                $C ' && req_word == s1_word)' ')'
bug "valid bit not checked"                      $C 's1_vld[w] && (' '('
bug "write hit does not set dirty"               $C 'if (wr_hit && |s1_wstrb)' "if (1'b0)"
bug "write without strobes sets dirty"           $C 'wr_hit && |s1_wstrb' 'wr_hit'
bug "dirty not cleared after write-back"         $C 'if (wb_beat && mem_wlast)' "if (1'b0)"
bug "write-back uses the new tag"                $C "(state == WB_CMD) ? line_tag : s1_tag" 's1_tag'
bug "write-back address ignores wready"          $C "(state == WB_CMD) || wb_beat" "(state == WB_CMD) || (state == WB_DATA)"
bug "LRU not updated on hits"                    $C 'if (run_hit) lru[s1_set]' 'if (run_hit && s1_replayed) lru[s1_set]'
bug "empty ways not used first"                  $C 'if (!s1_vld[p]) pick' "if (1'b0) pick"
bug "line valid after the first refill beat"     $C 'if (rf_last) state <= REPLAY' 'state <= REPLAY'
bug "replayed request counted as a hit"          $C 'run_hit && !s1_replayed' 'run_hit'
bug "flush leaves lines valid"                   $C 'if (state == FL_DONE)' "if (1'b0)"
bug "flush skips the last set"                   $C '(line_set == LAST_SET)' "(line_set == LAST_SET - 1'b1)"
bug "new request accepted during a miss"         $C '(!s1_valid || hit) &&' ''
bug "LRU: older way not demoted"                 rtl/repl_lru.v "if (used[j]) next[k] = 1'b0;" ''
bug "PLRU: bits point to the way just used"      rtl/repl_plru.v '~n[0]' 'n[0]'
wait
caught=0
for d in "$W"/[0-9]*; do
    n=$(<"$d/name")
    if grep -q "TEST FAILED" "$d/out"; then
        caught=$((caught + 1)); echo "CAUGHT  $n | first: $(grep -m1 -E 'ERR|PROTOCOL|FAILED' "$d/out" | sed 's/^ *//')"
    else echo "MISSED  $n | $(tail -1 "$d/out")"; fi
done
echo "$caught of $total bugs caught"
[ "$caught" = "$total" ]
