#!/bin/bash
# Formal proof with Yosys and Z3 (pip install z3-solver). Usage: make formal
#   base + induction : the properties hold for ever, for any input (k-induction)
#   cover            : the interesting situations can really happen
#   broken RTL       : a planted bug must be found with the properties that a
#                      core can notice, and three harmless changes must not
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; bad=0
build() {   # rtl folder, define, then N SETS LINE_WORDS DW AW PROTO
    yosys -q -p "read_verilog -sv -formal -DFORMAL $2 $1/*.v formal/fv_mesi.v; \
        chparam -set N $3 -set SETS $4 -set LINE_WORDS $5 -set DW $6 -set AW $7 -set PROTO $8 fv_mesi; \
        prep -flatten -top fv_mesi; memory_map; opt -full; async2sync; dffunmap; \
        write_smt2 -wires $W/m.smt2" > "$W/ylog" 2>&1 || { cat "$W/ylog"; exit 1; }
}
smt() { timeout 1500 yosys-smtbmc -s z3 "$@" "$W/m.smt2" > "$W/log" 2>&1; grep -q "Status: PASSED\|Status: passed" "$W/log"; }
why() { grep -m1 -oE '(p\[[0-9]\]\.)?(o\[[0-9]\]\.)?[ah]_[a-z0-9_]+' "$W/log"; }
prove() { smt -t 8 && smt -i -t 3; }
names=(MSI MESI MOESI)
for c in "2 1 1 8 2 0" "2 1 1 8 2 1" "2 1 1 8 2 2" "3 1 1 8 2 1" "3 1 1 8 2 2" "4 1 1 8 2 1" "2 2 2 8 3 1" "2 2 2 16 4 2"; do
    set -- $c; build rtl "" $c
    if prove; then r="PROVED"; else r="FAILED $(why)"; bad=1; fi
    printf '%-6s %s cores, %s sets, %s x %2s-bit lines: %s\n' "${names[$6]}" $1 $2 $3 $4 "$r"
done
build rtl -DCOVER 2 1 1 8 2 1
if smt -c -t 20; then r="all 5 reached"; else r="FAILED"; bad=1; fi
echo "cover points: $r"
patch() { rm -rf "$W/rtl"; cp -r rtl "$W/rtl"
    python3 -c "import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert s.count(a)==1; open(p,'w').write(s.replace(a,b))" "$W/rtl/$1" "$2" "$3" || { bad=1; return 1; }
    build "$W/rtl" -DVISIBLE 2 1 1 8 2 1; }
bug() { patch "$2" "$3" "$4" || return
    if smt -t 26; then r="NOT FOUND"; bad=1; else r="found by $(why)"; fi
    echo "broken RTL, $1: $r"; }
same() { patch "$2" "$3" "$4" || return
    if smt -t 16; then r="not visible to any core in 16 clocks"; else r="FAILED $(why)"; bad=1; fi
    echo "harmless change, $1: $r"; }
bug  "write slips in during a snoop" coherent_cache.v "is_wr && snp_valid && (snp_addr == line_a)" "1'b0"
bug  "E given although shared" snoop_bus.v "(shared || PROTO == 0) ? S : E" "(PROTO == 0) ? S : E"
bug  "shared dirty line not written to memory" snoop_bus.v "dirty && PROTO != 2" "dirty && PROTO == 0"
bug  "fixed priority" snoop_bus.v "last <= win;" ""
same "write-back also writes the tag" coherent_cache.v "(bus_cmd == RD || bus_cmd == RDX)" "(bus_cmd != UPGR)"
same "requester snoops itself" snoop_bus.v "(bs == SNOOP) ? ~me" "(bs == SNOOP) ? {N{1'b1}}"
same "cache drops the victim before memory is ready" snoop_bus.v "(bs == MEMW && cmd == WB && mem_ready)" "(bs == MEMW && cmd == WB && first)"
[ $bad = 0 ] && echo "FORMAL PASSED" || { echo "FORMAL FAILED"; exit 1; }
