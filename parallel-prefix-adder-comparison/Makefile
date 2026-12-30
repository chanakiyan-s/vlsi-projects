# Usage:  make sim        -> self-checking testbench, Icarus Verilog (60 configurations, about 20 minutes)
#         make cpu        -> compare with the adder of this computer (Verilator)
#         make formal     -> prove every adder equal to one plus sign
#         make bugs       -> inject deliberate bugs, the testbench must catch each
#         make hunt       -> random numbers against systematic tests, on a planted bug
#         make lint       -> Verilator lint, 288 configurations
#         make synth      -> Yosys generic synthesis of the default design
#         make structure  -> levels, cells, fan-out, wires of the prefix networks
#         make compare    -> size and delay of complete adders as gates
#         make delay      -> gate-level simulation, when is the sum ready?
#         make png        -> redraw docs/waveform.png
#         make clean
TOP     = prefix_adder
RTL     = $(wildcard rtl/*.v)
CPU_N   = 30000000
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	@mkdir -p sim
	bash tools/run_sim.sh | tee sim/sim.log

cpu:
	@mkdir -p obj_dir sim
	set -e; for a in 0 1 2 3 4 5 6 7 8; do \
	  verilator --cc --exe --build -O3 -CFLAGS "-O2 -DARCHP=$$a" -GW=64 -GARCH=$$a -GPIPE=0 --top-module $(TOP) \
	    --Mdir obj_dir/$$a $(RTL) $(CURDIR)/tools/check_cpu.cpp > obj_dir/build.log; \
	  obj_dir/$$a/V$(TOP) $(CPU_N); done | tee sim/cpu.log

formal:
	@mkdir -p sim
	bash tools/formal.sh | tee sim/formal.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

hunt:
	bash tools/hunt.sh | tee sim/hunt.log

lint:
	set -e; for w in 1 2 3 5 8 13 32 64; do for a in 0 1 2 3 4 5 6 7 8; do for p in 0 1 2 3; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -GW=$$w -GARCH=$$a -GPIPE=$$p \
	    --top-module $(TOP) $(RTL); done; done; done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -sv $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -6

structure:
	python3 tools/structure.py | tee synth/structure.log

compare:
	python3 tools/compare.py | tee synth/compare.log

delay:
	bash tools/delay.sh | tee sim/delay.log

png:
	bash tools/delay.sh vcd
	python3 tools/vcd2png.py sim/delay.vcd docs/waveform.png 195 275 a b cin ripple skip brent_kung kogge_stone

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v obj_dir

.PHONY: all sim cpu formal bugs hunt lint synth structure compare delay png clean
