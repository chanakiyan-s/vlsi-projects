#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks that the
# testbench fails. Usage: make bugs   (your RTL is never touched)
# To save time: 4-bit and 32-bit operands, and it stops at the first error.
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
bug() {   # description | file | original text | broken text | configurations to try
    total=$((total + 1))
    rm -rf "$W/p"; mkdir -p "$W/p"; cp -r rtl tb "$W/p/"
    plant "$2" "$3" "$4" || { echo "PATTERN NOT FOUND: $1"; return; }
    for k in ${5:-16 88}; do       # 16: MUL 1, DIV 1, 4 bits;  88: the same with 32 bits
        if ! (cd "$W/p" && iverilog -g2012 -s tb_muldiv -Ptb_muldiv.FIRST=$k -Ptb_muldiv.LAST=$k -o t.vvp rtl/*.v tb/muldiv_env.v tb/tb_muldiv.v); then
            echo "DOES NOT COMPILE: $1"; return; fi
        out=$(cd "$W/p" && timeout 200 vvp t.vvp +stop)
        if grep -q "TEST FAILED" <<<"$out"; then
            caught=$((caught + 1))
            printf 'CAUGHT  %-58s | %s\n' "$1" "$(grep -m1 "ERROR" <<<"$out" | sed 's/^ *ERROR *//' | cut -c1-70)"
            return
        fi
    done
    echo "MISSED  $1"
}
# configuration number = 36 * width + 12 * MUL_ARCH + 4 * DIV_ARCH + 2 * SKIP + (1 - FUSE)
U=rtl/muldiv_unit.v; D=rtl/div_core.v; M=rtl/mul_serial.v; F=rtl/mul_fast.v; L=rtl/lzc.v
bug "MULHSU treats rs2 as signed"                       $U "~req_op[1]};" "~&req_op[1:0]};"
bug "MULH and MULHU mixed up"                           $U "{req_op[1:0] != 2'b11, ~req_op[1]}" "{req_op[1:0] != 2'b01, ~req_op[1]}"
bug "word result not sign-extended"                     $U "{{XLEN-H{res[H-1]}}, res[H-1:0]}" "{{XLEN-H{1'b0}}, res[H-1:0]}"
bug "word division uses the full divisor"               $U "dw ? {{XLEN-H{ds & b_q[H-1]}}, b_q[H-1:0]} : b_q;" "b_q;"
bug "REM returns the quotient"                          $U "(op_q[1] ? d_r : d_q)" "(op_q[1] ? d_q : d_q)"
bug "reuse: only rs1 is compared"                       $U "(req_a == a_q) & (req_b == b_q)" "(req_a == a_q)"
bug "reuse: DIVU answer given for DIV"                  $U "(r_dm == div_mode)" "(r_dm[0] == div_mode[0])"
bug "reuse: MULHU answer given for MULH"                $U "| (r_mm == mul_mode)" "| 1'b1"
bug "reuse: old result kept when operands change"       $U "if (!same) begin have_mul <= 1'b0; have_div <= 1'b0; end" ""
bug "reuse: flag is set at the start, wrong after flush" $U "have_div <= 1'b0; div_mode <= r_dm;" "have_div <= 1'b1; div_mode <= r_dm;"
bug "flush does not reach the divider"                  $U ".start(d_start), .kill(flush)" ".start(d_start), .kill(1'b0)"
bug "flush: a new request is still accepted"            $U "assign req_ready  = ~flush &" "assign req_ready  ="
bug "response dropped when resp_ready is low"           $U "else if (resp_valid & resp_ready) st <= IDLE;" "else if (resp_valid) st <= IDLE;"
bug "tag not stored"                                    $U "assign resp_tag  = tag_q;" "assign resp_tag  = req_tag;"
bug "reset forgets the reuse flags"                     $U "have_mul <= 1'b0; have_div <= 1'b0; mul_mode <= 2'b00;" "mul_mode <= 2'b00;"
bug "divide by zero: quotient 0"                        $D "q <= {XLEN{1'b1}}; r <= {1'b0, n}; st" "q <= {XLEN{1'b0}}; r <= {1'b0, n}; st"
bug "divide by zero: remainder 0"                       $D "q <= {XLEN{1'b1}}; r <= {1'b0, n}; st" "q <= {XLEN{1'b1}}; r <= {XLEN+1{1'b0}}; st"
bug "remainder takes the sign of the quotient"          $D "neg_r <= n_neg;" "neg_r <= n_neg ^ d_neg;"
bug "quotient: sign of the divisor ignored"             $D "neg_q <= n_neg ^ d_neg;" "neg_q <= n_neg;"
bug "DIVU works with signed numbers"                    $D "wire n_neg = is_signed & n[XLEN-1];" "wire n_neg = n[XLEN-1];"
bug "one division step too few"                         $D "if (cnt == {{CW-1{1'b0}}, 1'b1}) st" "if (cnt == {{CW-2{1'b0}}, 2'd2}) st"
bug "non-restoring: no final correction"                $D "if (r[XLEN]) r <= r + {1'b0, d};" ""
bug "non-restoring: +1 of the subtraction missing"      $D "+ {{XLEN{1'b0}}, ~r[XLEN]};" ";"
bug "restoring: equal does not count as fits"           $D "assign s_q = ~diff[XLEN];" "assign s_q = ~diff[XLEN] & |diff;" "8 0 72"
bug "restoring: remainder not restored"                 $D "diff[XLEN] ? t : diff;" "diff;" "0"
bug "radix-4: 3 x d is only 2 x d"                      $D "{2'b0, d} + {1'b0, d, 1'b0};" "{1'b0, d, 1'b0};" "8"
bug "radix-4: digit 2 stores the remainder of digit 1"  $D "!t2[XLEN+2] ? t2[XLEN:0]" "!t2[XLEN+2] ? t1[XLEN:0]" "8"
bug "radix-4: top bit of 3 x d lost"                    $D "t - {1'b0, d3};" "t - {2'b0, d3[XLEN:0]};" "8 80"
bug "skip: one step too many skipped"                   $D "lzd - lzn + 1'b1;" "lzd - lzn;" "2"
bug "skip: radix-4 rounds the wrong way"                $D "bits[CW-1:1] + {{CW-2{1'b0}}, bits[0]}" "bits[CW-1:1]" "10"
bug "leading zeros: 0 counted as W-1"                   $L "c = W[L:0];" "c = W[L:0] - 1'b1;" "2 74"
bug "Booth: 011 gives +1 instead of +2"                 $M "addend = m <<< 1;" "addend = m;"
bug "Booth: remembered bit lost"                        $M "prev <= q[1];" "prev <= 1'b0;"
bug "Booth: unsigned b is sign-extended"                $M "{{2{b_signed & b[XLEN-1]}}, b}" "{{2{b[XLEN-1]}}, b}"
bug "Booth: arithmetic shift became logical"            $M "p <= sum[XLEN+2:2];" "p <= {1'b0, sum[XLEN+1:2]};"
bug "radix-2: last step does not subtract"              $M "(last & b_signed) ? pe - m : pe + m" "pe + m" "0"
bug "radix-2: a treated as unsigned"                    $M "wire signed [XLEN+1:0] m   = {xa[XLEN], xa};" "wire signed [XLEN+1:0] m   = {2'b00, a};" "0"
bug "fast multiplier: a treated as unsigned"            $F "{a_signed & a[XLEN-1], a}" "{1'b0, a}" "24"
bug "fast multiplier: b treated as unsigned"            $F "{b_signed & b[XLEN-1], b}" "{1'b0, b}" "24"
echo "$caught of $total bugs caught by the testbench"

# Can the proof find bugs too? (4-bit unit, only the part of the named instruction)
if command -v yosys-smtbmc > /dev/null && command -v "${SOLVER:-yices}" > /dev/null; then
    fc=0; ft=0
    fbug() {   # description | file | original | broken | instruction | configuration
        ft=$((ft + 1)); rm -rf "$W/p"; mkdir -p "$W/p"; cp -r rtl formal tools "$W/p/"
        plant "$2" "$3" "$4" || { echo "PATTERN NOT FOUND: $1"; return; }
        out=$(STAGES=$5 bash "$W/p/tools/formal.sh" $6)
        if grep -q COUNTEREXAMPLE <<<"$out"; then fc=$((fc + 1)); printf 'CAUGHT  %-58s | counterexample\n' "$1"; else echo "MISSED  $1: $out"; fi
    }
    echo "By formal proof:"
    fbug "reuse: only rs1 is compared"             $U "(req_a == a_q) & (req_b == b_q)" "(req_a == a_q)" 4 "4 1 1 0 1 1"
    fbug "reuse: old result kept when operands change" $U "if (!same) begin have_mul <= 1'b0; have_div <= 1'b0; end" "" 0 "4 1 1 0 1 1"
    fbug "remainder takes the sign of the quotient" $D "neg_r <= n_neg;" "neg_r <= n_neg ^ d_neg;" 6 "4 1 1 0 1 1"
    fbug "Booth: 011 gives +1 instead of +2"       $M "addend = m <<< 1;" "addend = m;" 3 "4 1 1 0 1 1"
    fbug "non-restoring: no final correction"      $D "if (r[XLEN]) r <= r + {1'b0, d};" "" 7 "4 1 1 1 1 1"
    fbug "reset forgets the reuse flags"           $U "have_mul <= 1'b0; have_div <= 1'b0; mul_mode <= 2'b00;" "mul_mode <= 2'b00;" base "4 1 1 0 1 1"
    fbug "divider state machine never finishes"    $D "if (cnt == {{CW-1{1'b0}}, 1'b1}) st" "if (1'b0) st" 5 "4 1 1 0 1 1"
    echo "$fc of $ft bugs caught by the proof"
    [ $fc = $ft ] || exit 1
fi
[ "$caught" = "$total" ]
