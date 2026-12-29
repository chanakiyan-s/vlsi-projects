#!/bin/bash
# Build the 8x8 load test for one configuration:  build_load.sh V D O1TURN
# no_inline.vlt keeps the router as one C++ class per node; without it the build of
# an 8x8 mesh takes many minutes.
set -e
V=$1; D=$2; O=$3; dir=obj_dir/load_${V}_${D}_${O}
mkdir -p obj_dir
[ -x $dir/Vnoc_mesh ] && [ $dir/Vnoc_mesh -nt tools/noc_load.cpp ] && [ -z "$(find rtl -newer $dir/Vnoc_mesh)" ] && exit 0
verilator --cc --exe --build -j 2 -O3 -Wno-fatal -Wno-lint --Mdir $dir --top-module noc_mesh \
  -GNX=8 -GNY=8 -GV=$V -GD=$D -GO1TURN=$O -CFLAGS "-O1 -DCV=$V -DCD=$D -DCO=$O" \
  tools/no_inline.vlt rtl/*.v $PWD/tools/noc_load.cpp > $dir.log 2>&1 || { tail -20 $dir.log; exit 1; }
