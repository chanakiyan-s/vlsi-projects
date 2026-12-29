# Usage:  make sim     -> compile + run self-checking testbench (Icarus Verilog)
#         make sva     -> same testbench with concurrent assertions (Verilator 5)
#         make formal  -> prove the properties for all inputs (Yosys + ABC)
#         make bugs    -> inject deliberate bugs, compare the three methods
#         make compare -> gates, flip-flops and logic depth for N = 4..64
#         make png     -> redraw docs/waveform.png from the simulation
#         make wave    -> open waveform in GTKWave
#         make synth   -> Yosys generic synthesis of all three arbiters
#         make lint    -> Verilator lint, several sizes
#         make clean
TOPS    = rr_arbiter rr_arbiter_rotate wrr_arbiter
TB      = tb_rr_arbiter
RTL     = $(wildcard rtl/*.v)
TBSRC   = $(wildcard tb/*.v)
SHELL   = /bin/bash -o pipefail

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp sim/$(TB).vvp | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

sva:
	@mkdir -p sim
	bash tools/run_sva.sh | tee sim/sva.log

formal:
	@mkdir -p sim
	bash formal/prove.sh | tee formal/formal.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

compare:
	bash tools/compare.sh | tee synth/compare.log

png:
	python3 tools/vcd2png.py sim/rr_arbiter.vcd docs/waveform.png 5 215 clk s_req s_accept rr_gnt rr_idx s_rr.mask s_rr.held wrr_gnt wrr_idx s_wrr.credit

wave:
	gtkwave sim/*.vcd &

lint:
	for t in $(TOPS); do for n in 1 2 4 5 8 16; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-MULTITOP -GN=$$n --top-module $$t $(RTL) || exit 1; \
	done; done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "$(foreach t,$(TOPS),design -reset; read_verilog $(RTL); synth -flatten -top $(t); check -assert;)"
	@grep -E '^=== |Number of cells|^ +\$$_DFF' synth/yosys.log

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim sva formal bugs compare png wave synth lint clean
