#!/bin/bash
# Formal proof of the codec: all data words, all patterns of 0, 1 and 2 wrong bits.
#
# direct  the solver gets everything at once: data and error pattern are free
# split   1. the encoder netlist holds XOR gates and nothing else, so it is linear:
#            enc(d ^ e) = enc(d) ^ enc(e), and the syndrome depends on the error only
#         2. so data = 0 stands for all data, and the solver only searches errors
# The runs with bug=1 contain a planted bug and must fail.
cd "$(dirname "$0")/.."
bad=0; log=$(mktemp)
run() {  # mode K CW HSIAO BAD expected
  local t0=$(date +%s.%N) res=UNKNOWN zero=0 lin=ok
  if [ $1 = split ]; then
    zero=1
    yosys -q -p "read_verilog -Irtl rtl/ecc_enc.v; chparam -set K $2 -set CW $3 -set HSIAO $4 ecc_enc
      hierarchy -top ecc_enc; proc; opt -full; techmap; opt; opt_clean
      select -assert-min 1 t:\$_XOR_; select -assert-none t:* t:\$_XOR_ %d" > $log 2>&1 || lin=NOT_LINEAR
  fi
  if timeout 600 yosys -q -p "read_verilog -Irtl rtl/ecc_enc.v rtl/ecc_dec.v formal/codec_miter.v
      chparam -set K $2 -set CW $3 -set HSIAO $4 -set BAD $5 -set ZERO $zero codec_miter
      hierarchy -top codec_miter; proc; flatten; opt -full; techmap; opt; abc -g AND,XOR; opt_clean
      sat -prove ok 1 -verify" > $log 2>&1; then res=PROVED
  elif grep -qi "proof did fail" $log; then res=COUNTEREXAMPLE; else tail -3 $log; fi
  [ $lin = ok ] || res=$lin
  printf "%-6s K=%3d CW=%d %-7s bug=%d  %-14s %5.1f s\n" $1 $2 $3 $([ $4 = 1 ] && echo Hsiao || echo Hamming) $5 $res $(echo "$(date +%s.%N) - $t0" | bc)
  [ $res = $6 ] || bad=1
}
for h in 0 1; do for s in "4 4" "8 5" "16 6"; do run direct $s $h 0 PROVED; done; done
run direct 16 6 1 1 COUNTEREXAMPLE
for h in 0 1; do for s in "8 5" "16 6" "32 7" "40 7" "64 8" "74 8" "128 9"; do run split $s $h 0 PROVED; done; done
rm -f $log
[ $bad = 0 ] && echo "ALL PROOFS AS EXPECTED" || { echo "PROOF PROBLEM"; exit 1; }
