#!/bin/bash
# Copies the RTL to a temporary folder, plants one bug at a time and checks that the
# testbench fails. Bugs in the core are also given to the formal proof (it takes 1 second).
# Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
bug() {   # number | description | file | original text | broken text
    local p="$W/$1" f=""; mkdir -p "$p"; cp rtl/*.v "$p/"
    python3 - "$p/$3" "$4" "$5" <<'P' || { echo "PATTERN NOT FOUND: $2" > "$p/res"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    iverilog -g2012 -Itb -s tb_present -Ptb_present.N=100 -Ptb_present.FAULTS=200 -o "$p/t.vvp" "$p"/*.v \
        tb/stream_model.v tb/faulty_core.v tb/tb_present.v 2> "$p/cc" || { echo "DOES NOT COMPILE: $2" > "$p/res"; return; }
    timeout 600 vvp -n "$p/t.vvp" > "$p/out" 2>&1
    if [ "$3" != present80_guard.v ] && [ "$3" != present_sbox_inv.v ]; then
        bash formal/prove.sh "$p" core > "$p/prf" 2>&1
        grep -q "NOT PROVED" "$p/prf" && f="+ proof fails" || f="  PROOF: $(head -1 "$p/prf")"
    fi
    if grep -q "TEST FAILED" "$p/out" && ! grep -q "TEST PASSED" "$p/out"; then
        printf 'CAUGHT  %-56s %-14s | %s\n' "$2" "$f" "$(grep -m1 'ERR\|TIMEOUT' "$p/out" | tr -s ' ' | cut -c1-90)" > "$p/res"
    else echo "MISSED  $2 $f" > "$p/res"; fi
}
# The original must pass with the same settings, or a "caught" bug would mean nothing.
bug 00 "original" present80_core.v "round <= round + 5'd1" "round <= round + 5'd1"
grep -q "TEST PASSED" "$W/00/out" && grep -q "PROVED for all" "$W/00/prf" || { echo "THE ORIGINAL DOES NOT PASS"; exit 1; }
echo "original design: test passed, proof passed"; rm "$W/00/res"
n=0
b() { n=$((n + 1)); bug "$(printf %02d $n)" "$@" & while [ "$(jobs -r | wc -l)" -ge "$(nproc)" ]; do wait -n; done; }
S=present_sbox.v; I=present_sbox_inv.v; R=present_round.v; C=present80_core.v; G=present80_guard.v
b "S-box: one AND term missing"                          $S "y0 = a ^ c ^ d ^ (b & c)" "y0 = a ^ c ^ d"
b "S-box: output y3 not inverted"                        $S "y3 = ~(" "y3 = ("
b "inverse S-box: one input swapped"                     $I "y0 = ~(a ^ c ^ (b & d))" "y0 = ~(a ^ c ^ (b & c))"
b "round: permutation slices 1 and 2 swapped"            $R ".y1(state_next[31:16]), .y2(state_next[47:32])" ".y2(state_next[31:16]), .y1(state_next[47:32])"
b "round: round key taken from the wrong end"            $R "state ^ rk[79:16]" "state ^ rk[63:0]"
b "key schedule: rotate by 60 instead of 61"             $R "{rk[18:0], rk[79:19]}" "{rk[19:0], rk[79:20]}"
b "key schedule: round number one bit too low"           $R "{top, rot[75:20], rot[19:15] ^ round, rot[14:0]}" "{top, rot[75:19], rot[18:14] ^ round, rot[13:0]}"
b "key schedule: S-box on the top bits missing"          $R "assign rk_next = {top," "assign rk_next = {rot[79:76],"
b "core: last key addition missing"                      $C "out_valid ? state ^ rk[79:16]" "out_valid ? state"
b "core: one round too few"                              $C "round == 5'd31" "round == 5'd30"
b "core: round counter starts at 0"                      $C "round <= 5'd1;" "round <= 5'd0;"
b "core: state visible while it is still working"        $C "out_valid ? state ^ rk[79:16] : 64'h0" "state ^ rk[79:16]"
b "core: accepts a block while the output is stalled"    $C "(out_valid && out_ready);
" "out_valid;
"
b "core: answer disappears without out_ready"            $C "if (out_valid && out_ready) fsm" "if (out_valid) fsm"
b "core: reset forgets the state machine"                $C "fsm   <= IDLE;
            round <= 5'd0;" "round <= 5'd0;"
b "guard: data check compares only 63 bits"              $G "(dec != pt)" "(dec[63:1] != pt[63:1])"
b "guard: data check removed"                            $G "&& (dec != pt)" "&& 1'b0"
b "guard: early answer not noticed"                      $G "(c_out_valid != due)" "(due && !c_out_valid)"
b "guard: late answer not noticed"                       $G "(c_out_valid != due)" "(c_out_valid && !due)"
b "guard: idle core not watched"                         $G "bad_idle || bad_time" "bad_time"
b "guard: unchecked ciphertext visible during the check" $G "u_out_valid ? ct : 64'h0" "(u_out_valid || fsm == CHECK) ? ct : 64'h0"
b "guard: valid already in the check phase"              $G "assign u_out_valid = (fsm == SEND)" "assign u_out_valid = (fsm == SEND) || (fsm == CHECK && cnt == 0)"
b "guard: unlocks itself after an alarm"                 $G "default: fsm <= LOCK" "default: fsm <= IDLE"
b "guard: key always visible to the core"                $G "c_in_valid ? u_in_key : 80'h0" "u_in_key"
b "guard: key not erased after an alarm"                 $G "alarm <= {bad_idle, bad_time, bad_data};
            pt  <= 64'h0; ct  <= 64'h0; dec <= 64'h0; rk <= 80'h0;" "alarm <= {bad_idle, bad_time, bad_data};
            pt  <= 64'h0; ct  <= 64'h0; dec <= 64'h0;"
b "guard: alarm bits for time and data swapped"          $G "{bad_idle, bad_time, bad_data}" "{bad_idle, bad_data, bad_time}"
b "guard: backward key schedule, wrong round number"     $G "rk[19:15] ^ cnt, rk[14:0]" "rk[19:15] ^ (cnt - 5'd1), rk[14:0]"
b "guard: decryption stops one round early"              $G "(fsm == CHECK) && (cnt == 5'd0) && (dec" "(fsm == CHECK) && (cnt == 5'd1) && (dec"
wait
cat "$W"/*/res
c=$(cat "$W"/*/res | grep -c "^CAUGHT"); echo "$c of $n bugs caught"
[ "$c" = "$n" ] && ! grep -q "PROOF:" "$W"/*/res
