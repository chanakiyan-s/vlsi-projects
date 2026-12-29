#!/bin/bash
# Copies the project to a temporary folder, plants one bug at a time and checks
# that the testbench fails. Usage: make bugs   (your RTL is never touched)
# The number is the mask of the configurations to simulate (see tb_sha256.v):
# 8 = default, 2 = UNROLL 1 without PRECOMP, 1 = plain, 128 = UNROLL 2, 2048 = UNROLL 4
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
caught=0; total=0
bug() {   # description | configurations | file | original text | broken text
    total=$((total + 1))
    rm -rf "$W/p"; mkdir -p "$W/p/sim"; cp -r rtl tb "$W/p/"
    python3 - "$W/p/$3" "$4" "$5" <<'P' || { echo "PATTERN NOT FOUND: $1"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    if ! (cd "$W/p" && iverilog -g2012 -Ptb_sha256.CONFIGS=$2 -o t.vvp rtl/*.v tb/*.v); then echo "DOES NOT COMPILE: $1"; return; fi
    out=$(cd "$W/p" && vvp -n t.vvp +stop)
    if grep -q "TEST FAILED" <<<"$out"; then
        caught=$((caught + 1))
        printf 'CAUGHT  %-54s | %s\n' "$1" "$(grep -m1 "ERROR" <<<"$out" | sed "s/^ *ERROR *//")"
    else echo "MISSED  $1"; fi
}
R=rtl/sha256_round.v; C=rtl/sha256_core.v; P=rtl/sha256_pad.v
bug "one wrong bit in K[63]"                             8 rtl/sha256_k.v 'c67178f2' 'c67178f3'
bug "Ch selects f and g the wrong way round"             8 $R 'g ^ (e & (f ^ g))' 'f ^ (e & (f ^ g))'
bug "one product missing in Maj" 8 $R '(c & (a | b))' '(c & a)'
bug "one rotation of sum1 off by one"                    8 $R '{e[24:0], e[31:25]}' '{e[23:0], e[31:24]}'
bug "carry word not shifted in the compressor"           8 $R 'csa_c = {m[30:0], 1'"'"'b0};' 'csa_c = m;'
bug "plain adder version forgets sum0"                   1 $R 't2 = sum0 + maj' 't2 = maj'
bug "sig0 rotates where it must shift"                   8 $C "{3'b0, p[31:3]}" '{p[2:0], p[31:3]}'
bug "schedule uses W[t-6] instead of W[t-7]"             8 $C 'ext[i+9]' 'ext[i+10]'
bug "wrong word of the SHA-224 initial value"            8 $C 'befa4fa4' 'befa4fa5'
bug "SHA-224 flag lost in messages of several blocks"    8 $C 'if (blk_first) sha224_q <= blk_sha224;' 'sha224_q <= blk_first && blk_sha224;'
bug "SHA-224 digest shows its eighth word"               8 $C "sha224_q ? 32'd0 : hash[31:0]" 'hash[31:0]'
bug "one round too few"                                  8 $C "7'd64 - STEP" "7'd63 - STEP"
bug "hash not forwarded when a block follows at once"  128 $C '(fsm == ADD) ? hash_sum : hash' 'hash'
bug "K+h for the next block prepared with the wrong h"   8 $C 'third + k + s[32*(i+UNROLL) +: 32]' 'third + k + (final_t ? s[32*i +: 32] : s[32*(i+UNROLL) +: 32])'
bug "precomputed value uses K of the current round"   2048 $C '(PRECOMP != 0) ? t_next : t;' 't;'
bug "first block starts from the previous hash"          2 $C 'blk_first ? (blk_sha224 ? IV224 : IV256)' '(blk_first && fsm != DONE) ? (blk_sha224 ? IV224 : IV256)'
bug "core takes a block while a digest is waiting"       8 $C '(fsm == DONE && dig_ready)' '(fsm == DONE)'
bug "unfinished hash visible at the output"              8 $C "dig_valid ? {hash" '1 ? {hash'
bug "no extra block when 56 bytes are in the last one"   8 $P "(pos == 4'd13) ? LEN : ZERO" "(pos == 4'd13 || pos == 4'd15) ? LEN : ZERO"
bug "no 1 bit after a message of whole words"            8 $P "ONE:     word = 32'h80000000;" "ONE:     word = 32'h00000000;"
bug "invalid bytes of the last word not masked"          8 $P "{in_data[31:8],  8'h80}" 'in_data'
bug "length counts bytes instead of bits"                8 $P "{blocks, tail, 3'b000}" "{3'b000, blocks, tail}"
bug "length is 32 bits wide"                             8 $P 'cnt[0] ? length[31:0] : length[63:32]' "cnt[0] ? length[31:0] : 32'd0"
bug "length not cleared between messages"                8 $P 'blk_sha224 <= in_sha224;
                    blocks     <= 55'"'"'d0;' 'blk_sha224 <= in_sha224;'
bug "mode input read with every word"                    8 $P 'if (take) begin' 'if (take) begin blk_sha224 <= in_sha224;'
bug "clear forgets the message schedule"                 8 $C 'end else if (clear) begin
            fsm <= IDLE;  t <= 6'"'"'d0;  last_q <= 1'"'"'b0;  sha224_q <= 1'"'"'b0;
            w <= 512'"'"'d0;' 'end else if (clear) begin
            fsm <= IDLE;  t <= 6'"'"'d0;  last_q <= 1'"'"'b0;  sha224_q <= 1'"'"'b0;'
bug "clear leaves the start flag wrong"                  8 $P "end else if (clear) begin
            st <= DATA;  cnt <= 5'd0;  buffer <= 512'd0;  blocks <= 55'd0;  tail <= 6'd0;
            start <= 1'b1;" "end else if (clear) begin
            st <= DATA;  cnt <= 5'd0;  buffer <= 512'd0;  blocks <= 55'd0;  tail <= 6'd0;"
bug "padder accepts a word into a full buffer"           8 $P '(st == DATA) && !full' '(st == DATA)'
echo "$caught of $total bugs caught"
[ "$caught" = "$total" ]
