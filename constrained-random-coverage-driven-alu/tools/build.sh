#!/bin/bash
# Usage: [EXTRA="verilator options"] tools/build.sh <build dir> <W> <rtl files...>
set -e
dir=$1; w=$2; shift 2
mkdir -p "$dir"
here=$(cd "$(dirname "$0")/.." && pwd)
verilator --binary --timing --trace -j 2 --output-split 0 -Wno-fatal -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC \
  --x-assign unique --x-initial unique -GW="$w" --top-module tb_top -CFLAGS "-O1 -I$here/tb" --Mdir "$dir" $EXTRA \
  "$here/tb/cov_pkg.sv" "$here/tb/alu_tb_pkg.sv" "$here/tb/tb_top.sv" "$here/tb/alu_dpi.cpp" "$@" \
  > "$dir/build.log" 2>&1 || { tail -30 "$dir/build.log"; exit 1; }
