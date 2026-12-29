# Usage:  make sim        -> all 12 configurations, Icarus Verilog (about 4 minutes)
#         make quick      -> only the default configuration (about 20 seconds)
#         make long       -> many more tests, compiled with Verilator (needs version 5)
#         make crosscheck -> recompute the digests of the last run with Python hashlib
#         make bugs       -> inject deliberate bugs, the testbench must catch each
#         make lint       -> Verilator lint, all 12 configurations
#         make synth      -> Yosys generic synthesis
#         make compare    -> gates, flip-flops and logic depth per configuration
#         make constants  -> write rtl/sha256_k.v again from the prime numbers
#         make png        -> redraw docs/waveform.png
#         make wave       -> open waveform in GTKWave
#         make clean
TOP     = sha256_top
TB      = tb_sha256
RTL     = $(wildcard rtl/*.v)
TBSRC   = $(wildcard tb/*.v)
SHELL   = /bin/bash -o pipefail

all: sim lint synth

sim:
	@mkdir -p sim
	@rm -f sim/vec_*.txt
	iverilog -g2012 -Wall -Wno-timescale -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp -n sim/$(TB).vvp +vec +wave | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

quick:
	@mkdir -p sim
	iverilog -g2012 -Wno-timescale -P$(TB).CONFIGS=8 -o sim/quick.vvp $(RTL) $(TBSRC)
	vvp -n sim/quick.vvp +wave | tee sim/quick.log
	@grep -q "ALL TESTS PASSED" sim/quick.log

long:
	@mkdir -p sim
	@rm -f sim/vec_*.txt
	verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style --top-module $(TB) \
	  -GN_RANDOM=3000 -GN_CHAIN=1000 -GMAX_LEN=1100 -GMILLION=1 \
	  --Mdir sim/obj_dir -o long $(TBSRC) $(RTL) > sim/build.txt
	sim/obj_dir/long +vec | tee sim/long.log
	@grep -q "ALL TESTS PASSED" sim/long.log

crosscheck:
	python3 tools/crosscheck.py | tee sim/crosscheck.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

compare:
	@mkdir -p synth
	bash tools/compare.sh | tee synth/compare.log

constants:
	python3 tools/gen_constants.py

png:
	python3 tools/vcd2png.py sim/sha256.vcd docs/waveform.png 30 1010 clk in_valid in_ready in_last blk_valid u_core.fsm u_core.t u_core.w u_core.s dig_valid digest

wave:
	gtkwave sim/*.vcd &

lint:
	for u in 1 2 4; do for p in 0 1; do for c in 0 1; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -GUNROLL=$$u -GPRECOMP=$$p -GCSA=$$c --top-module $(TOP) $(RTL) || exit 1; \
	done; done; done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -6

clean:
	rm -rf sim/*.vvp sim/*.vcd sim/vec_*.txt sim/obj_dir sim/build.txt synth/*_netlist.v

.PHONY: all sim quick long crosscheck bugs compare constants png wave lint synth clean
