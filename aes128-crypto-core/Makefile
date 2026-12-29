# Usage:  make sim        -> self-checking testbench, Icarus Verilog (about 1 minute)
#         make long       -> same tests with many more random messages (several minutes)
#         make crosscheck -> recompute every simulated block with OpenSSL
#                            (needs: pip install cryptography)
#         make bugs       -> inject 20 deliberate bugs, the testbench must catch each
#         make lint       -> Verilator lint, all four configurations
#         make synth      -> Yosys generic synthesis
#         make compare    -> gates, flip-flops and logic depth per configuration
#         make png        -> redraw docs/waveform.png
#         make wave       -> open waveform in GTKWave
#         make clean
TOP     = aes128_modes
TB      = tb_aes128
RTL     = $(wildcard rtl/*.v)
TBSRC   = $(wildcard tb/*.v)
SHELL   = /bin/bash -o pipefail

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp sim/$(TB).vvp +vec +wave | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

long:
	@mkdir -p sim
	iverilog -g2012 -Wno-timescale -P$(TB).N_RANDOM=1500 -P$(TB).N_CHAIN=1000 -o sim/long.vvp $(RTL) $(TBSRC)
	vvp sim/long.vvp +vec | tee sim/long.log
	@grep -q "ALL TESTS PASSED" sim/long.log

crosscheck:
	python3 tools/crosscheck.py sim/vectors.txt | tee sim/crosscheck.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

compare:
	@mkdir -p synth
	bash tools/compare.sh | tee synth/compare.log

png:
	python3 tools/vcd2png.py sim/aes128.vcd docs/waveform.png 575 850 clk key_valid key_ready in_valid in_ready u_core.fsm u_core.round u_core.state u_core.rk out_valid out_ready out_data

wave:
	gtkwave sim/*.vcd &

lint:
	for c in 0 1; do for d in 0 1; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -GCOMPOSITE=$$c -GDECRYPT=$$d --top-module $(TOP) $(RTL) || exit 1; \
	done; done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -6

clean:
	rm -rf sim/*.vvp sim/*.vcd sim/vectors.txt synth/*_netlist.v

.PHONY: all sim long crosscheck bugs compare png wave lint synth clean
