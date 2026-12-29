#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks
# that the testbench fails. Usage: make bugs   (your RTL is never touched)
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
caught=0; total=0
bug() {   # description | file | original text | broken text
    total=$((total + 1))
    rm -rf "$W/p"; mkdir -p "$W/p/sim"; cp -r rtl tb "$W/p/"
    python3 - "$W/p/$2" "$3" "$4" <<'P' || { echo "PATTERN NOT FOUND: $1"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    if ! (cd "$W/p" && iverilog -g2012 -o t.vvp rtl/*.v tb/*.v); then echo "DOES NOT COMPILE: $1"; return; fi
    out=$(cd "$W/p" && vvp t.vvp +quick)
    if grep -q "TEST FAILED" <<<"$out"; then
        caught=$((caught + 1))
        printf 'CAUGHT  %-52s | %s\n' "$1" "$(grep -m1 "ERROR" <<<"$out" | sed "s/^ *ERROR *//" | grep . || echo "exhaustive S-box check")"
    else echo "MISSED  $1"; fi
}
bug "one wrong entry in the S-box table"           rtl/aes_sbox_table.v 'b054bb16' 'b054bb17'
bug "wrong LAMBDA in the composite field"          rtl/aes_sbox_cf.v "LAMBDA = 4'hC;" "LAMBDA = 4'h8;"
bug "InvShiftRows moves the wrong way"             rtl/aes_round.v '((c + 4 - r) % 4)' '((c + r) % 4)'
bug "MixColumns also in the last round"            rtl/aes_round.v 'last ? keyed : dec' 'dec'
bug "InvMixColumns without the pre-multiplication" rtl/aes_round.v 'dec ? pre(keyed[32*k +: 32])' 'dec ? keyed[32*k +: 32]'
bug "wrong Rcon in round 9"                        rtl/aes128_core.v "rcon = 8'h1B" "rcon = 8'h1D"
bug "backward key step uses the wrong word"        rtl/aes_key_step.v 'back ? (w3 ^ w2) : w3' 'w3'
bug "backward Rcon off by one"                     rtl/aes128_core.v "4'd11 - round" "4'd10 - round"
bug "decryption starts from the first round key"   rtl/aes128_core.v 'state <= in_data ^ (dec_in ? rk_last : rk_first)' 'state <= in_data ^ rk_first'
bug "nine rounds instead of ten"                   rtl/aes128_core.v "(round == 4'd10)" "(round == 4'd9)"
bug "waiting key does not block data"              rtl/aes128_core.v 'key_ok && !key_valid &&' 'key_ok &&'
bug "waiting configuration does not block data"    rtl/aes128_modes.v 'core_in_ready && !cfg_valid;' 'core_in_ready;'
bug "CBC chain not forwarded at full speed"        rtl/aes128_modes.v 'give ? core_out : chain' 'chain'
bug "CBC decrypt chains plaintext"                 rtl/aes128_modes.v 'is_cbc_dec ? hold : core_out' 'core_out'
bug "CTR decrypt runs the cipher backwards"        rtl/aes128_modes.v 'decrypt && !is_ctr' 'decrypt'
bug "CTR counter carries through 32 bits only"     rtl/aes128_modes.v "inc_carry <= inc_digit[16];" "inc_carry <= inc_digit[16] && (inc_step == 3'd0);"
bug "counter rotation stops one digit early"       rtl/aes128_modes.v "inc_step != 3'd7" "inc_step != 3'd6"
bug "input held while valid, not when accepted"    rtl/aes128_modes.v 'if (take)
                hold' 'if (in_valid)
                hold'
bug "half-finished state visible at the output"    rtl/aes128_core.v "out_valid ? state : 128'h0" 'state'
bug "zeroize forgets the last round key"           rtl/aes128_core.v "zeroize) begin
            fsm <= IDLE;  round <= 4'd0;  key_ok <= 1'b0;  dec_q <= 1'b0;
            state <= 128'h0;  rk <= 128'h0;  rk_first <= 128'h0;  rk_last <= 128'h0;" "zeroize) begin
            fsm <= IDLE;  round <= 4'd0;  key_ok <= 1'b0;  dec_q <= 1'b0;
            state <= 128'h0;  rk <= 128'h0;  rk_first <= 128'h0;"
echo "$caught of $total bugs caught"
[ "$caught" = "$total" ]
