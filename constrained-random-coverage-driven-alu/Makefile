# Usage:  make sim    -> model check, exhaustive 8-bit run, random runs in 4 widths (about 2 minutes)
#         make run MODE=feedback SEED=3 N=20000 W=32     -> one run
#         make lint   -> Verilator lint of the RTL in 4 widths
#         make synth  -> Yosys synthesis
#         make bugs   -> bug injection with three kinds of stimulus (about 12 minutes)
#         make curve  -> coverage against number of operations
#         make rank   -> merge many runs and rank the seeds
#         make codecov -> line, branch and toggle coverage of the RTL
#         make png    -> redraw the waveform
TOP    = alu_pipe
RTL    = rtl/alu_pipe.v rtl/alu_shift.v rtl/alu_count.v
TB     = $(wildcard tb/*)
W      = 32
MODE   = feedback
SEED   = 1
N      = 20000
WIDTHS = 8 16 32 64
SHELL  = /bin/bash

all: sim lint synth

build/w%/Vtb_top: $(RTL) $(TB) tools/build.sh
	tools/build.sh build/w$* $* $(RTL)

sim: $(WIDTHS:%=build/w%/Vtb_top)
	@mkdir -p sim
	@set -o pipefail; tools/regression.sh 2>&1 | tee sim/sim.log

run: build/w$(W)/Vtb_top
	./build/w$(W)/Vtb_top +MODE=$(MODE) +N=$(N) +verilator+seed+$(SEED)

lint:
	@for w in $(WIDTHS); do verilator --lint-only -Wall $(RTL) --top-module $(TOP) -GW=$$w \
	  && echo "lint clean: W=$$w" || exit 1; done

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF|Found and reported" synth/yosys.log | tail -6

bugs:
	@mkdir -p sim
	@set -o pipefail; python3 -u tools/bug_injection.py 2>&1 | tee sim/bugs.log

curve: build/w32/Vtb_top
	@set -o pipefail; python3 tools/coverage_curve.py | tee sim/coverage_curve.log

rank: build/w32/Vtb_top
	@set -o pipefail; python3 tools/rank_seeds.py | tee sim/rank.log

codecov:
	@set -o pipefail; tools/code_coverage.sh | tee sim/code_coverage.log

png: build/w8/Vtb_top
	./build/w8/Vtb_top +MODE=constrained +N=60 +WAVE +verilator+seed+$(SEED) > /dev/null
	python3 tools/vcd2png.py sim/tb_top.vcd docs/waveform.png 30 330 clk in_valid in_ready in_op in_a in_b in_use_acc hazard out_valid out_ready out_res out_flags q

clean:
	rm -rf build sim/*.vcd sim/cov synth/*_netlist.v

.PHONY: all sim run lint synth bugs curve rank codecov png clean
.PRECIOUS: build/w%/Vtb_top
