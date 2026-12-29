#!/bin/bash
# The M unit inside the 5-stage pipeline. Usage: make core
# 1. random RV32IM programs, end state compared with an emulator
# 2. C programs compiled for RV32I (software multiply and divide) and RV32IM
cd "$(dirname "$0")/.." || exit 1
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
N=${N:-100}; fail=0
python3 tools/core_programs.py random "$N" "$T" || exit 1
python3 tools/core_programs.py bench cpu/bench_rv32i.hex "$T/i.exp" || exit 1
python3 tools/core_programs.py bench cpu/bench_rv32im.hex "$T/im.exp" || exit 1
build() { iverilog -g2012 -Icpu -s tb_cpu -Ptb_cpu.MUL_ARCH=$1 -Ptb_cpu.DIV_ARCH=$2 -Ptb_cpu.SKIP=$3 -Ptb_cpu.FUSE=$4 \
              -o "$T/c.vvp" cpu/*.v rtl/*.v || exit 1; }
echo "Random programs: 13 words of end state each"
for x in "0 0 0 0" "1 0 1 1" "1 1 1 1" "2 2 1 1" "2 1 0 1" "0 2 0 0"; do
    set -- $x; build $x; ok=0; ins=0
    for ((i = 0; i < N; i++)); do
        r=$(vvp "$T/c.vvp" +hex="$T/p$i.hex" +exp="$T/p$i.exp" +n=13 | grep -E "ERROR|DONE|TIMEOUT")
        if grep -q "DONE 13 words compared, 0 errors" <<<"$r"; then ok=$((ok + 1)); ins=$((ins + $(sed 's/.*clocks, \([0-9]*\) .*/\1/' <<<"$r")))
        else fail=1; echo "p$i: $r"; fi
    done
    echo "MUL_ARCH=$1 DIV_ARCH=$2 SKIP=$3 FUSE=$4 : $ok of $N programs correct, $ins instructions"
done
echo
echo "C programs, clocks (results compared with the emulator)"
printf '%-42s %9s %9s %9s %9s %9s\n' "" matmul to_text gcd fir_q31 result
row() { # name hex exp
    r=$(vvp "$T/c.vvp" +hex=$2 +exp=$3 +n=4)
    if grep -q "DONE 4 words compared, 0 errors" <<<"$r"; then v=correct; else v=WRONG; fail=1; fi
    printf '%-42s %9s %9s %9s %9s %9s\n' "$1" $(awk '/MARK/ {print $3}' <<<"$r") $v
}
build 1 0 1 1; row "RV32I, software from libgcc" cpu/bench_rv32i.hex "$T/i.exp"
for x in "0 0 0 0" "0 0 0 1" "1 0 0 1" "1 0 1 1" "1 2 1 1" "2 2 1 0" "2 2 1 1"; do set -- $x; build $x
    row "RV32IM, MUL=$1 DIV=$2 SKIP=$3 FUSE=$4" cpu/bench_rv32im.hex "$T/im.exp"; done
[ $fail = 0 ] && echo "CORE TEST PASSED" || { echo "CORE TEST FAILED"; exit 1; }
