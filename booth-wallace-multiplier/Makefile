# Usage:  make sim        -> self-checking testbench, Icarus Verilog
#         make cpu        -> compare with the multiplier of this computer (Verilator)
#         make bugs       -> inject deliberate bugs, the testbench must catch each
#         make lint       -> Verilator lint, 48 configurations
#         make synth      -> Yosys generic synthesis of the default design
#         make compare    -> gates and logic depth of all architectures
#         make sat        -> how fast formal equivalence checking gets hard
#         make png        -> redraw docs/waveform.png
#         make wave       -> open waveform in GTKWave
#         make clean
TOP     = booth_wallace_mult
RTL     = $(wildcard rtl/*.v)
CPU_N   = 20000000
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	@mkdir -p sim
	bash tools/run_sim.sh | tee sim/sim.log

cpu:
	@mkdir -p obj_dir sim
	set -e; for w in 32 64; do for x in "1 1" "0 2"; do set -- $$x; \
	  verilator --cc --exe --build -O3 -CFLAGS "-O2 -DWIDTH=$$w -DBOOTHP=$$1 -DTREEP=$$2" \
	    -GW=$$w -GBOOTH=$$1 -GTREE=$$2 -GMAC=1 -GPIPE=0 --top-module $(TOP) \
	    --Mdir obj_dir/$${w}_$$1$$2 $(RTL) $(CURDIR)/tools/check_cpu.cpp > obj_dir/build.log; \
	  obj_dir/$${w}_$$1$$2/V$(TOP) $(CPU_N); done; done | tee sim/cpu.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

lint:
	set -e; for w in 16 5 32 53; do for b in 0 1; do for t in 0 1 2; do for m in 0 1; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -GW=$$w -GBOOTH=$$b -GTREE=$$t -GMAC=$$m \
	    --top-module $(TOP) $(RTL); done; done; done; done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -sv $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -6

compare:
	@mkdir -p synth
	bash tools/compare.sh | tee synth/compare.log

sat:
	@mkdir -p sim
	bash tools/sat_growth.sh | tee sim/sat.log

png:
	python3 tools/vcd2png.py sim/mult.vcd docs/waveform.png 10 115 clk demo.rst_n demo.in_valid demo.a demo.b demo.a_signed demo.b_signed demo.c demo.ts_q demo.tc_q demo.out_valid demo.p

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v obj_dir

.PHONY: all sim cpu bugs lint synth compare sat png wave clean
