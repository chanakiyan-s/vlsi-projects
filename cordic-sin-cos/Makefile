# Usage:  make sim        -> self-checking testbench, Icarus Verilog (about 2 minutes)
#         make crosscheck -> compare the simulated results with a Python model,
#                            and measure the spectrum of the oscillator
#         make bugs       -> inject deliberate bugs, the testbench must catch each
#         make study      -> error against iterations and guard bits, docs/accuracy.png
#         make lint       -> Verilator lint, five configurations
#         make synth      -> Yosys generic synthesis of the default design
#         make compare    -> gates, flip-flops and logic depth, both architectures
#         make png        -> redraw docs/waveform.png
#         make wave       -> open waveform in GTKWave
#         make clean
TOP     = cordic_sincos
TB      = tb_cordic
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
	python3 tools/crosscheck.py | tee sim/crosscheck.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

study:
	python3 tools/study.py docs/accuracy.png | tee sim/study.log

# parameters: PIPELINED W PW N G
lint:
	set -e; for c in "1 16 16 16 6" "0 16 16 16 6" "1 12 10 11 4" "0 24 32 25 7" "1 8 12 7 1"; do set -- $$c; \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -GPIPELINED=$$1 -GW=$$2 -GPW=$$3 -GN=$$4 -GG=$$5 --top-module cordic_nco $(RTL); \
	done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -6

compare:
	@mkdir -p synth
	bash tools/compare.sh | tee synth/compare.log

png:
	python3 tools/vcd2png.py sim/cordic.vcd docs/waveform.png 15 400 clk in_valid in_ready phase dut.g_iter.u_core.step dut.g_iter.u_core.q dut.g_iter.u_core.x dut.g_iter.u_core.y dut.g_iter.u_core.z out_valid sin cos

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd sim/*.txt synth/*_netlist.v

.PHONY: all sim crosscheck bugs study lint synth compare png wave clean
