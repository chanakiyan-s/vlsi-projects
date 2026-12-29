# Usage:  make sim        -> self-checking testbench, Icarus Verilog
#         make crosscheck -> compare the simulated results with numpy, measure the
#                            frequency response, docs/response.png
#         make bugs       -> inject deliberate bugs, the testbench must catch each
#         make lint       -> Verilator lint, eight configurations
#         make synth      -> Yosys generic synthesis of the default design
#         make compare    -> gates, flip-flops and logic depth of all architectures
#         make png        -> redraw docs/waveform.png
#         make wave       -> open waveform in GTKWave
#         make clean
TOP     = fir_filter
TB      = tb_fir
RTL     = $(wildcard rtl/*.v)
TBSRC   = $(wildcard tb/*.v)
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp sim/$(TB).vvp +vec +wave | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

crosscheck:
	python3 tools/crosscheck.py docs/response.png | tee sim/crosscheck.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

# default filter in all architectures, then small and odd sizes (all coefficients 0.5)
lint:
	set -e; for a in 0 1 2 3; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -GARCH=$$a --top-module $(TOP) $(RTL); \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -GARCH=$$a -GN=7 -GDW=12 -GCW=8 "-GCOEFS=56'h40404040404040" --top-module $(TOP) $(RTL); \
	done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -sv $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -6

compare:
	@mkdir -p synth
	bash tools/compare.sh | tee synth/compare.log

png:
	python3 tools/vcd2png.py sim/fir.vcd docs/waveform.png 10 180 clk rst_n in_valid in_data dut.g_symmetric.u_core.v out_valid out_data

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd sim/*.txt synth/*_netlist.v

.PHONY: all sim crosscheck bugs lint synth compare png wave clean
