#!/bin/bash
# Copies the project to a temporary folder, plants one bug per copy and checks that
# a test fails. Usage: make bugs   (your RTL is never touched)
# "env": the predictor testbench. "cpu": the CPU against the instruction set simulator.
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
total=0
bug() {   # test | description | file | original text | broken text
    total=$((total + 1)); local d="$W/$(printf %02d $total)"
    mkdir -p "$d/sim"; cp -r rtl tb cpu sw tools "$d/"; echo "$2" > "$d/name"
    python3 - "$d/$3" "$4" "$5" <<'P' || { echo "PATTERN NOT FOUND" > "$d/out"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    if [ "$1" = env ]; then
        (cd "$d" && iverilog -g2012 -Irtl -s tb_branch_predictor -o t.vvp rtl/*.v tb/*.v && timeout 900 vvp t.vvp +stop) > "$d/out" 2>&1 &
    else
        (cd "$d" && PYTHONDONTWRITEBYTECODE=1 python3 tools/run_cpu.py 20) > "$d/out" 2>&1 &
    fi
    while [ "$(jobs -rp | wc -l)" -ge "$(nproc)" ]; do wait -n; done
}
T=rtl/branch_predictor.v; B=rtl/bp_btb.v; D=rtl/bp_direction.v; C=rtl/bp_counter_table.v; S=rtl/bp_ras.v; K=cpu/riscv_core_bp.v
bug env "counter wraps from 3 to 0"                     $C "(old == 2'd3 ? 2'd3 : old + 2'd1)" "(old + 2'd1)"
bug env "counters reset to strongly not taken"          $C "mem[k] <= 2'd1" "mem[k] <= 2'd0"
bug env "gshare trained with a different hash"          $D ".waddr(hash(u_pc, u_ghr))" ".waddr(u_pc)"
bug env "gshare trained with the newest history"        $T ".u_ghr(m_ghr)" ".u_ghr(ghr)"
bug env "chooser trained when both agree"               $D "u_valid && (u_bim != u_gsh)" "u_valid"
bug env "chooser learns the wrong way round"            $D ".up(u_gsh == u_taken)" ".up(u_bim == u_taken)"
bug env "history not repaired after a misprediction"    $T "else if (repair)                   ghr <= x_cond ? ghr_fix[GHR_W-1:0] : m_ghr;" ""
bug env "history repair forgets the real direction"     $T "x_cond ? ghr_fix[GHR_W-1:0] : m_ghr" "m_ghr"
bug env "history shifts while fetch is stalled"         $T "else if (if_valid && en && is_cond)" "else if (en && is_cond)"
bug env "target not compared"                           $T "(ex_taken && ex_target != ex_pred_target)" "1'b0"
bug env "not-taken branch redirects to its target"      $T "ex_taken ? ex_target : {x_link, ex_pc[1:0]}" "ex_target"
bug env "BTB: tag not compared"                         $B "vld[p_set][i] && p_ent[i*EW + AW + 3 +: TAG_W] == p_tag" "vld[p_set][i]"
bug env "BTB: known branch stored a second time"        $B "u_hit ? hit_way : has_free" "has_free"
bug env "BTB: empty way not used first"                 $B "has_free ? free_way : ptr[u_set]" "ptr[u_set]"
bug env "BTB: victim pointer never moves"               $B "if (evict) ptr" "if (1'b0) ptr"
bug env "BTB: never-taken branches stored too"          $B "store  = u_valid && u_taken" "store  = u_valid && (u_taken || u_type == \`BP_COND)"
bug env "BTB: stale entry stays"                        $B "if (drop)" "if (1'b0)"
bug env "stack: pointer not repaired"                   $S "b_ptr  = r_valid ? r_ptr  : ptr" "b_ptr  = ptr"
bug env "stack: overwritten top not repaired"           $S "if (r_valid)         mem[r_ptr] <= r_top;" ""
bug env "stack: count runs past the depth"              $S "push && b_cnt != FULL" "push"
bug env "stack: empty stack still predicts"             $T " && ras_cnt != 0" ""
bug env "stack: call missed by the BTB is not pushed"   $S "b_type = r_valid ? r_type" "b_type = r_valid ? \`BP_NONE"
bug env "stack: pushes the call, not the next address"  $T ".r_link(x_link)" ".r_link(x_pc)"
bug env "fetch wins over repair"                        $S "b_type = r_valid ? r_type : f_valid ? f_type" "b_type = f_valid ? f_type : r_valid ? r_type"
bug env "disabled unit still learns"                    $T "train  = ex_valid && en" "train  = ex_valid"
bug env "classifier: x5 is not a link register"         rtl/bp_classify.v "(rs1 == 5'd1) || (rs1 == 5'd5)" "(rs1 == 5'd1)"
bug cpu "CPU: prediction lost between ID and EX"        $K "idex_pt     <= ifid_pt;" "idex_pt     <= 1'b0;"
bug cpu "CPU: wrong instruction in ID not flushed"      $K "else if (redirect || stall)" "else if (stall)"
bug cpu "CPU: JALR target not reported"                 $K "assign ex_target = idex_jalr ?" "assign ex_target = 1'b0 ?"
bug cpu "CPU: fetch not held during a load-use stall"   $K "else if (!stall)     pc" "else pc"
bug cpu "CPU: history shifts during a stall"            $K ".if_valid(!stall && !redirect)" ".if_valid(!redirect)"
wait
caught=0
for d in "$W"/??; do
    if grep -q "PATTERN NOT FOUND\|rror: \|yntax error\|Traceback" "$d/out"; then v="BROKEN "; why=$(tail -1 "$d/out")
    elif grep -q "TEST FAILED" "$d/out"; then v="CAUGHT "; caught=$((caught + 1)); why=$(grep -m1 "\[ERR\]" "$d/out" | sed 's/ *\[ERR\] *//')
    else v="MISSED "; why=$(tail -1 "$d/out"); fi
    printf '%s %-46s | %s\n' "$v" "$(cat "$d/name")" "$why"
done
echo "$caught of $total bugs caught"
[ "$caught" = "$total" ]
