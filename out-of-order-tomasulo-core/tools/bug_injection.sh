#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks that a test
# fails. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
caught=0; total=0
plant() {  # file | original text | broken text
    python3 - "$W/p/$1" "$2" "$3" <<'P'
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
}
run() {    # parameters: build and run all tests, print the first error
    (cd "$W/p" && verilator --binary --timing -j 0 -CFLAGS -O1 --x-assign unique --x-initial unique -Wno-fatal -Wno-lint \
        -Wno-style -Irtl -Itb --top-module tb_ooo_core --Mdir "$W/o" $1 rtl/*.v tb/*.v -o t) > "$W/log" 2>&1 || { echo BUILD; return; }
    local t; for t in "+timing=1" "+hex=sw/selfmod.hex" "+seeds=300"; do
        [ -n "$1" ] && [ "$t" = "+timing=1" ] && continue       # the clock counts are for the default core
        (cd "$W/p" && timeout 300 "$W/o/t" $t) > "$W/out" 2>&1
        if ! grep -q "TEST PASSED" "$W/out"; then
            [ "$t" = "+timing=1" ] && grep -m1 WRONG "$W/out" && return
            grep -m1 -E "ERROR|never happened" "$W/out" || echo "simulation stopped"; return
        fi
    done
    echo NONE
}
bug() {    # description | file | original text | broken text | parameters
    total=$((total + 1))
    rm -rf "$W/p" "$W/o"; mkdir -p "$W/p"; cp -r rtl tb sw "$W/p/"
    plant "rtl/$2.v" "$3" "$4" || { echo "PATTERN NOT FOUND: $1"; return; }
    local r; r=$(run "$5")
    case $r in
        BUILD) echo "DOES NOT COMPILE: $1" ;;
        NONE)  echo "MISSED  $1" ;;
        *)     caught=$((caught + 1)); printf 'CAUGHT  %-56s | %s\n' "$1" "$(sed 's/^ *ERROR *//; s/^ *//; s/  */ /g' <<<"$r" | cut -c1-78)" ;;
    esac
}
mkdir -p "$W/p"; cp -r rtl tb sw "$W/p/"
[ "$(run "")" = NONE ] || { echo "the original design does not pass"; exit 1; }
RAT=rename_table; ROB=reorder_buffer; RS=reservation_station; LSQ=load_store_queue; C=ooo_core
bug "commit clears a register that was renamed again"       $RAT "if (com_we & (tag[com_rd] == com_tag)) live" "if (com_we) live"
bug "commit does not reach the checkpoints"                 $RAT "if (com_we & (ck_tags[k][com_rd*TW +: TW] == com_tag)) ck_busy[k][com_rd] <= 1'b0;" ""
bug "commit in the clock of a recovery is forgotten"        $RAT "if (com_we & (back_tags[com_rd*TW +: TW] == com_tag)) back_busy[com_rd] = 1'b0;" ""
bug "checkpoint misses the commit of its own clock"         $RAT "ck_busy[k] <= live;" "ck_busy[k] <= busy;"
bug "checkpoints of squashed branches are never freed"      $RAT "(res_miss & ((ck_owner[k] - head) > res_age))" "1'b0"
bug "full checkpoint table ignored"                         $C "~(is_br & ck_full & (CKPTS != 0))" "1'b1" "-GCKPTS=1"
bug "recovery keeps one wrong instruction"                  $ROB "tail <= head + {1'b0, kill_age} + one;" "tail <= head + {1'b0, kill_age} + one + one;"
bug "station: squash compares raw tags, not ages"           $RS "(kill & ((tag[i] - head) > kill_age))" "(kill & (tag[i] > kill_tag))"
bug "station: youngest first instead of oldest first"       $RS "((tag[i] - head) < best)" "((tag[i] - head) > best)"
bug "station: second operand misses the bus"                $RS "if (~rdy2[i] & (src2[i] == cdb_tag))" "if (1'b0)"
bug "dispatch misses a result that is on the bus right now" $C "| r1_done | hit1;" "| r1_done;"
bug "dispatch misses a result waiting in the ROB"           $C "| r2_done | hit2;" "| hit2;"
bug "dispatch reads the old register, not the ROB"          $C "val1 = ~b1 ? rf1" "val1 = (~b1 | r1_done) ? rf1"
bug "dispatch continues in the clock of a recovery"         $C "can & ~flush & ~kill;" "can & ~flush;"
bug "x0 is renamed like any register"                       decoder "if (exc | (instr[11:7] == 5'd0)) wr_rd" "if (exc) wr_rd"
bug "squash does not reach the multiplier"                  mul_unit "(kill & (d1 > ka))" "1'b0"
bug "squash does not reach the divider"                     div_unit "(kill & (dt > ka))" "1'b0"
bug "integer unit issues while the bus is taken"            $C ".class_ok({1'b1, bus_free})" ".class_ok(2'b11)"
bug "multiplier result lost when a load uses the bus"       $C "mul_take = mul_v & ~ld_v & ~div_v" "mul_take = mul_v"
bug "full reorder buffer ignored"                           $C "can = ~rob_full &" "can ="
bug "full load/store queue ignored"                         $C "~(is_mem & lsq_full)" "1'b1"
bug "load passes a store with unknown address"              $LSQ "~sel_v & ~unknown &" "~sel_v &"
bug "load takes data of the oldest matching store"          $LSQ "if (is_st[jx] & (addr" "if (~hit & is_st[jx] & (addr"
bug "load takes a partly matching store as a whole"         $LSQ "whole = ((lm & ~sm) == 4'd0)" "whole = 1'b1"
bug "load takes store data that has not arrived"            $LSQ "(whole & hrdy)) begin" "whole) begin"
bug "load ignores matching stores"                          $LSQ "((sm & lm) != 4'd0)" "1'b0"
bug "load waits for every older store"                      $LSQ "unknown = unknown | ~aok[iy]" "unknown = 1'b1"
bug "forwarded bytes in the wrong position"                 $LSQ "data[jx] << {addr[jx][1:0], 3'b000}" "data[jx]"
bug "answer for a squashed load is accepted"                $LSQ "if (~lb_dead[i]) begin" "begin"
bug "trap does not mark loads on their way"                 $LSQ "else if (flush | (kill & young[lb_idx[i]]))" "else if (kill & young[lb_idx[i]])"
bug "device is read speculatively"                          $LSQ "(~addr[iy][31] | (tag[iy] == head_tag))" "1'b1"
bug "misaligned store reaches memory"                       $ROB "store_req  = ready & ~exc[h] &" "store_req  = ready &"
bug "misaligned jump target is not reported"                $C "wire jalr_bad    = jalr_target[1];" "wire jalr_bad    = 1'b0;"
bug "branch with misaligned target traps when not taken"    $C "br_bad = i_taken & i_btgt[1]" "br_bad = i_btgt[1]"
bug "trap does not empty the core"                          $ROB "wire flush = com_trap | com_late;" "wire flush = com_late;"
bug "CSR instruction does not wait for older ones"          $C "~(is_sys & ~rob_empty)" "1'b1"
bug "FENCE.I does not wait for older stores"                decoder "if (f3 == 3'd1) begin unit = \`U_SYS; is_fencei" "if (f3 == 3'd1) begin is_fencei"
bug "fetch does not wait for JALR"                          fetch_unit "wait_jalr <= is_jalr;" "wait_jalr <= 1'b0;"
bug "branch history is never trained"                       fetch_unit "tr_valid & tr_taken  &" "1'b0 &"
bug "late recovery is not requested"                        $C "res_miss & (CKPTS == 0)" "1'b0" "-GCKPTS=0"
bug "traps count as retired instructions"                   $C ".retire(commit_valid)" ".retire(commit_valid | com_trap)"
bug "MULHSU treats rs2 as signed"                           mul_unit "b[31] & ~op[1]" "b[31] & (op != 2'd3)"
bug "signed division by zero gives +1"                      div_unit "(sa ^ sb) & (b != 32'd0)" "(sa ^ sb)"
echo "$caught of $total bugs caught"
[ $caught = $total ] && echo "TEST PASSED" || echo "TEST FAILED"
