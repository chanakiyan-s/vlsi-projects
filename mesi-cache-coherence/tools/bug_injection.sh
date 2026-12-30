#!/bin/bash
# Copies the RTL to a temporary folder, plants one bug at a time and checks that
# the testbench fails. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
bug() {   # number | configurations | description | file | original text | broken text
    local p="$W/$1" i; mkdir -p "$p"; cp -r rtl "$p/"
    python3 - "$p/rtl/$4" "$5" "$6" <<'P' || { echo "PATTERN NOT FOUND: $3" > "$p/res"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    if ! iverilog -g2012 -s tb_mesi -o "$p/t.vvp" "$p"/rtl/*.v tb/mesi_env.v tb/tb_mesi.v 2>/dev/null; then echo "DOES NOT COMPILE: $3" > "$p/res"; return; fi
    echo "MISSED  $3" > "$p/res"
    for i in $2; do
        timeout 200 vvp "$p/t.vvp" +stop +only=$i +n=500 2>&1 | grep -m1 "ERROR" > "$p/out"
        if [ -s "$p/out" ]; then
            printf 'CAUGHT  %-58s | %s\n' "$3" "$(sed 's/^ *ERROR *//; s/ (t = .*//' "$p/out" | tr -s ' ')" > "$p/res"
            break
        fi
    done
    rm -f "$p/t.vvp"
}
n=0
b() { n=$((n + 1)); bug "$(printf %02d $n)" "$@" & while [ "$(jobs -r | wc -l)" -ge "$(nproc)" ]; do wait -n; done; }
C=coherent_cache.v; B=snoop_bus.v
b "0"   "store allowed in S, no upgrade"                        $C "st == M || st == E)" "st == M || st == E || st == S)"
b "0"   "store on E does not become M"                          $C "if (commit_wr) state[3*idx +: 3] <= M;" ""
b "0"   "E asks the bus before a store"                         $C "(!is_wr || st == M || st == E)" "(!is_wr || st == M)"
b "0"   "store slips in during a snoop of the same line"        $C "is_wr && snp_valid && (snp_addr == line_a)" "1'b0"
b "0"   "snoop hit without comparing the tag"                   $C "(sst != I) && (tag[sidx] == snp_addr[LA-1 -: TW])" "(sst != I)"
b "0"   "lookup ignores the tag"                                $C "(st != I) && (tag[idx] == line_a[LA-1 -: TW])" "(st != I)"
b "0"   "lookup ignores the I state"                            $C "(st != I) && (tag[idx]" "(tag[idx]"
b "0"   "a write snoop leaves the line in S"                    $C "snp_inv ? I :" "snp_inv ? S :"
b "0"   "a read snoop invalidates too much"                     $C "(snp_keep && snp_dirty) ? O : S" "I"
b "0"   "dirty line not reported to the bus"                    $C "snp_hit && (sst == M || sst == O)" "1'b0"
b "2"   "MOESI: owned line not reported as dirty"               $C "snp_hit && (sst == M || sst == O)" "snp_hit && (sst == M)"
b "2"   "MOESI: owned victim dropped"                           $C "!match && (st == M || st == O)" "!match && (st == M)"
b "0"   "dirty victim dropped"                                  $C "!match && (st == M || st == O)" "!match && (st == O)"
b "0"   "clean victim written back"                             $C "!match && (st == M || st == O)" "!match && (st != I)"
b "0"   "write-back uses the address of the new line"           $C "victim ? victim_addr : line_a" "line_a"
b "0"   "store miss reads without asking for ownership"         $C "is_wr ? RDX : RD" "RD"
b "0"   "command frozen: a lost upgrade is not converted"       $C "assign bus_cmd   = victim ? WB : match ? UPGR : is_wr ? RDX : RD;" "reg fz; reg [1:0] fc; wire [1:0] cc = victim ? WB : match ? UPGR : is_wr ? RDX : RD;
    always @(posedge clk or negedge rst_n) if (!rst_n) fz <= 0; else begin fz <= bus_req && !bus_done; if (!fz) fc <= cc; end
    assign bus_cmd = fz ? fc : cc;"
b "0"   "fetch-and-add adds 1 too much during a snoop"          $C "(op == 2'd2) ? cpu_rdata + wdata" "(op == 2'd2) ? cpu_rdata + wdata + {{(DW-1){1'b0}}, snp_valid}"
b "0"   "byte strobes ignored"                                  $C "op != 2'd1 || wstrb[b]" "1'b1"
b "0"   "byte strobes used for swap"                            $C "op != 2'd1 || wstrb[b]" "op == 2'd2 || wstrb[b]"
b "0"   "tag not written on a fill"                             $C "tag[idx]  <= line_a[LA-1 -: TW];" ""
b "0"   "fetch-and-add allowed on a shared line"                $C "(!is_wr || st == M || st == E)" "(!is_wr || op == 2'd2 || st == M || st == E)"
b "0"   "reset does not clear the states"                       $C "if (!rst_n) state <= {SETS{I}};" "if (!rst_n) state <= state;"
b "0"   "bus: write-back data always from core 0"               $B "line <= req_wline[LB*win +: LB]" "line <= req_wline[0 +: LB]"
b "0"   "bus: last core is never snooped"                       $B "(bs == SNOOP) ? ~me" "(bs == SNOOP) ? (~me & ({N{1'b1}} >> 1))"
b "0"   "bus: E given although others have the line"            $B "(shared || PROTO == 0) ? S : E" "(PROTO == 0) ? S : E"
b "0"   "bus: E never given"                                    $B "(shared || PROTO == 0) ? S : E" "S"
b "1"   "MSI: E given"                                          $B "(shared || PROTO == 0) ? S : E" "shared ? S : E"
b "0"   "bus: upgrade treated as a read snoop"                  $B "snp_inv   = (cmd != RD)" "snp_inv   = (cmd == 2'd1)"
b "0"   "bus: shared dirty line not written to memory"          $B "(cmd == RD && dirty && PROTO != 2) ? MEMW" "(cmd == RD && dirty && PROTO == 0) ? MEMW"
b "0"   "bus: needless memory write when ownership moves"       $B "(cmd == RD && dirty && PROTO != 2) ? MEMW" "(dirty && PROTO != 2) ? MEMW"
b "0"   "bus: old memory data used although a cache is dirty"   $B "(|snp_dirty) ? FILL : MEMR" "MEMR"
b "0"   "bus: fixed priority instead of round robin"            $B "last <= win;" ""
b "0"   "bus: memory data taken without waiting"                $B "if (mem_rvalid) bs <= FILL" "bs <= FILL"
b "0"   "bus: write-back does not wait for the memory"          $B "MEMW:  if (mem_ready)  bs" "MEMW:  bs"
b "0"   "writes always go to word 0 of the line"                $C "merged[DW*word + 8*b +: 8]" "merged[8*b +: 8]"
b "0"   "swap returns the new value"                            $C "line[DW*word +: DW]" "(op == 2'd3) ? wdata : line[DW*word +: DW]"
b "0"   "bus: snoop looks at the data of the wrong core"        $B "snp_line[LB*c +: LB]" "snp_line[LB*((c+1)%N) +: LB]"
b "0"   "bus: MESI keeps the owner like MOESI"                  $B "snp_keep  = (PROTO == 2)" "snp_keep  = 1'b1"
b "2"   "MOESI: owner does not stay owner"                      $B "snp_keep  = (PROTO == 2)" "snp_keep  = 1'b0"
wait
cat "$W"/*/res
t=$(cat "$W"/*/res | wc -l); c=$(grep -c "^CAUGHT" <(cat "$W"/*/res))
echo "$c of $t bugs caught"; [ "$c" = "$t" ]
