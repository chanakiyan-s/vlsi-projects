#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks
# that the testbench fails. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
bug() {   # number | description | file | original text | broken text
    local p="$W/$1" i; mkdir -p "$p"; cp -r rtl tb "$p/"
    python3 - "$p/rtl/$3" "$4" "$5" <<'P' || { echo "PATTERN NOT FOUND: $2" > "$p/res"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    if ! (cd "$p" && iverilog -g2012 -s tb_axi4_mem_slave -o t.vvp rtl/*.v tb/axi_env.v tb/tb_axi4_mem_slave.v 2>/dev/null); then echo "DOES NOT COMPILE: $2" > "$p/res"; return; fi
    echo "MISSED  $2" > "$p/res"
    for i in 0 2 1 3 7; do      # most bugs already show in the default configuration
        (cd "$p" && timeout 600 vvp t.vvp +stop +only=$i > out)
        if grep -q "ERROR" "$p/out"; then
            printf 'CAUGHT  %-60s | %s\n' "$2" "$(grep -m1 "ERROR" "$p/out" | sed 's/^ *ERROR *//; s/ (clock .*//')" > "$p/res"
            break
        fi
    done
    rm -f "$p/t.vvp"
}
# This one is for the proof: a wrong byte address inside the right bus word is harmless
# for the memory, so no simulation can see it.
proof() {   # description | file | original text | broken text
    n=$((n + 1)); local p="$W/00"; mkdir -p "$p"; cp -r rtl "$p/"
    python3 -c 'import sys
p, a, b = sys.argv[1:]; s = open(p).read(); assert s.count(a) == 1; open(p, "w").write(s.replace(a, b))' "$p/rtl/$2" "$3" "$4" || return
    if RTL="$p/rtl" bash tools/formal.sh | grep -q "^burst.*FAILED"; then printf 'CAUGHT  %-60s | %s\n' "$1" "by the formal proof" > "$p/res"
    else echo "MISSED  $1" > "$p/res"; fi
}
n=0
b() { n=$((n + 1)); bug "$(printf %02d $n)" "$@" & while [ "$(jobs -r | wc -l)" -ge "$(nproc)" ]; do wait -n; done; }
N=axi_burst_next.v; K=axi_burst_check.v; M=axi_excl_monitor.v; R=axi_rd_ch.v; S=axi_wr_ch.v; T=axi4_mem_slave.v
proof "ADDR: later beats keep the unaligned offset"          $N "(addr & ~smask) + smask" "addr + smask"
b "ADDR: WRAP does not wrap"                                  $N "(addr & ~wmask) | (inc & wmask)" "inc"
b "ADDR: WRAP window ignores the size"                        $N "({8'd0, len} << size) | smask" "{8'd0, len} | smask"
b "ADDR: FIXED counts up"                                     $N "2'b00:   next = addr;" "2'b00:   next = inc;"
b "CHECK: only one upper address bit is looked at"            $K "|(addr >> MEM_AW)" "addr[MEM_AW]"
b "CHECK: a burst may cross 4 KB"                             $K "bad_wrap || bad_4k" "bad_wrap"
b "CHECK: unaligned start counted twice in the 4 KB rule"     $K "addr[11:0] & ~smask[11:0]" "addr[11:0]"
b "CHECK: FIXED longer than 16 beats"                         $K "bad_type || bad_fix" "bad_type"
b "CHECK: WRAP with an unaligned start"                       $K " ||
                                         (addr[6:0] & smask[6:0]) != 7'd0);" ");"
b "CHECK: beats wider than the bus"                           $K "outside || too_wide" "outside"
b "CHECK: reserved burst type"                                $K "bad_type || " ""
b "CHECK: exclusive burst not aligned to its size"            $K " && ((addr[6:0] & tmask[6:0]) == 7'd0)" ""
b "CHECK: exclusive FIXED burst"                              $K "(burst != 2'b00) && len16 && pow2" "len16 && pow2"
b "MONITOR: only a write to the first address counts"         $M "wr_addr) & ~ignore) == 0" "wr_addr)) == 0"
b "MONITOR: other bytes of the same word are missed"          $M "mask[g] | WORD}" "mask[g]}"
b "MONITOR: address is not compared"                          $M "(addr[i] == chk_addr) && " ""
b "MONITOR: length is not compared"                           $M "(mask[i] == chk_mask) && " ""
b "MONITOR: size is not compared"                             $M " && (size[i] == chk_size)" ""
b "MONITOR: ID is not compared"                               $M "valid[g] && (id[g] == chk_id)" "valid[g]"
b "MONITOR: a reservation can be used twice"                  $M "touched[g] || (consume && chk_same[g])" "touched[g]"
b "MONITOR: old reservation of the same ID stays"             $M "have_same = |same_id" "have_same = 1'b0"
b "MONITOR: reservations survive a reset"                     $M "if (!rst_n)                                      valid[g] <= 1'b0;" "if (!rst_n)                                      valid[g] <= valid[g] === 1'b1;"
b "MONITOR: always the same place is given up"                $M "turn <= {turn[EX_N-2:0], turn[EX_N-1]}" "turn <= turn"
b "MONITOR: reservation starts 4 clocks too late"             $T "axi_excl_monitor #(.ID_W(ID_W), .MEM_AW(MEM_AW), .SIZE_M(SIZE_M), .EX_N(EX_N)) u_mon (.clk(aclk), .rst_n(aresetn),
            .arm(arm), .arm_id(arm_id), .arm_addr(arm_addr), .arm_mask(arm_mask), .arm_size(arm_size)," "localparam LW = ID_W + MEM_AW + 11;
        reg [4*LW-1:0] d = 0;
        always @(posedge aclk) d <= {d[3*LW-1:0], arm, arm_id, arm_addr, arm_mask, arm_size};
        wire a4; wire [ID_W-1:0] i4; wire [MEM_AW-1:0] ad4; wire [6:0] m4; wire [2:0] s4;
        assign {a4, i4, ad4, m4, s4} = d[4*LW-1 -: LW];
        axi_excl_monitor #(.ID_W(ID_W), .MEM_AW(MEM_AW), .SIZE_M(SIZE_M), .EX_N(EX_N)) u_mon (.clk(aclk), .rst_n(aresetn),
            .arm(a4), .arm_id(i4), .arm_addr(ad4), .arm_mask(m4), .arm_size(s4),"
b "READ: does not reserve a place in the output queue"        $R "issue = busy && (credit != 0)" "issue = busy"
b "READ: a gap between bursts"                                $R "(!busy || (issue && last))" "(!busy)"
b "READ: refused read shows memory data"                      $R "m_bad ? {DATA_W{1'b0}} : ram_q" "ram_q"
b "READ: refused read says OKAY"                              $R "m_bad ? 2'b10 : {1'b0, m_ex}" "{1'b0, m_ex}"
b "READ: EXOKAY for every locked read"                        $R "ex    <= arm;" "ex    <= h_lock;"
b "READ: locked read of a bad shape is reserved"              $R "load && h_lock && h_ex_ok" "load && h_lock"
b "READ: RREADY goes straight into the request path"          $R "assign arready = !q_full;" "assign arready = !q_full && rready;"
b "WRITE: refused burst is stored"                            $S "beat && !bad && (!lock || pass)" "beat && (!lock || pass)"
b "WRITE: failed exclusive write is stored"                   $S "beat && !bad && (!lock || pass)" "beat && !bad"
b "WRITE: exclusive check only for the first beat"            $S "(ex_ok && chk_hit) : pass_r" "(ex_ok && chk_hit) : 1'b1"
b "WRITE: exclusive check again for each beat"                $S "first ? (ex_ok && chk_hit) : pass_r" "(ex_ok && chk_hit)"
b "WRITE: strobes are ignored"                                $S "wstrb & {(DATA_W/8){store}}" "{(DATA_W/8){store}}"
b "WRITE: beats without strobes break reservations"           $S "mon_wr   = |ram_we" "mon_wr   = store"
b "WRITE: failed exclusive write breaks other reservations"   $S "mon_wr   = |ram_we" "mon_wr   = beat && !bad && |wstrb"
b "WRITE: missing WLAST is not reported"                      $S "bad || last_err || !wlast" "bad || last_err"
b "WRITE: early WLAST is not reported"                        $S "bad || last_err || !wlast" "bad || !wlast"
b "WRITE: response already with the first beat"               $S ".wr(beat && last), .din" ".wr(beat && first), .din"
b "WRITE: response queue can overflow"                        $S "!q_empty && (places != 0) &&" "!q_empty &&"
b "WRITE: a gap between bursts"                               $S "(!busy || (beat && last))" "(!busy)"
b "WRITE: response has the ID of the next burst"              $S ".din({id, resp})" ".din({h_id, resp})"
b "WRITE: WREADY waits for WVALID through logic"              $S "assign wready = busy;" "assign wready = busy && wvalid;"
b "RAM: read returns the neighbour lane"                      sdp_ram.v "if (we[b]) mem[waddr][8*b +: 8] <= wdata[8*b +: 8]" "if (we[b]) mem[waddr][8*b +: 8] <= wdata[8*(DATA_W/8-1-b) +: 8]"
b "QUEUE: accepts data when it is full"                       sync_fifo.v "assign full  = (wp == {~rp[AW], rp[AW-1:0]})" "assign full  = 1'b0"
wait
cat "$W"/*/res
c=$(cat "$W"/*/res | grep -c ^CAUGHT); echo "$c of $n bugs caught"; [ "$c" = "$n" ]
