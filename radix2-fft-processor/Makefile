# Usage:  make sim        -> rounder unit test + 33 FFT runs, Icarus Verilog (about 6 minutes)
#         make quick      -> one short run of each architecture (a few seconds)
#         make crosscheck -> compare simulated results with numpy (about 6 minutes)
#         make bugs       -> inject deliberate bugs, the testbench must catch each
#         make formal     -> SAT proofs of the memory sharing and the 3-multiplier trick
#         make lint       -> Verilator lint, both tops, five configurations
#         make synth      -> Yosys generic synthesis of both designs, 256 points
#         make compare    -> multipliers, memory, gates and clocks of both architectures
#         make study      -> accuracy study, docs/accuracy.png
#         make png        -> redraw docs/waveform.png
#         make clean
TOP     = fft_r2sdf
RTL     = $(wildcard rtl/*.v)
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	bash tools/run_sim.sh | tee sim/sim.log

quick:
	for a in 0 1 2; do iverilog -g2012 -Wall -Wno-timescale -Ptb_fft.ARCH=$$a -o sim/quick.vvp $(RTL) tb/tb_fft.sv && vvp -n sim/quick.vvp || exit 1; done

crosscheck:
	python3 tools/crosscheck.py | tee sim/crosscheck.log

bugs:
	python3 tools/bug_injection.py | tee sim/bugs.log

formal:
	bash formal/run.sh | tee synth/formal.log

# parameters: LOGN W TW RND MUL3
lint:
	set -e; for t in fft_r2sdf fft_iter; do for c in "8 16 16 2 0" "2 8 8 0 1" "3 12 10 1 0" "10 16 18 2 1" "12 24 24 2 0"; do set -- $$c; \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -GLOGN=$$1 -GW=$$2 -GTW=$$3 -GRND=$$4 -GMUL3=$$5 --top-module $$t $(RTL); \
	done; done
	verilator --lint-only -Wall -Wno-DECLFILENAME -GNATURAL=0 --top-module fft_r2sdf $(RTL)
	@echo "lint clean"

synth:
	@mkdir -p synth; rm -f synth/yosys.log
	for t in fft_r2sdf fft_iter; do \
	  yosys -q -p "read_verilog $(RTL); synth -flatten -top $$t; tee -a synth/yosys.log check -assert; tee -a synth/yosys.log stat; write_verilog -noattr synth/$${t}_netlist.v" || exit 1; \
	done
	@grep -E "^===|Number of cells|_DFF|problems" synth/yosys.log

compare:
	python3 tools/compare.py | tee synth/compare.log

study:
	python3 tools/study.py docs/accuracy.png | tee sim/study.log

png:
	iverilog -g2012 -Wno-timescale -Ptb_fft.LOGN=3 -Ptb_fft.FRAMES=5 -o sim/wave.vvp $(RTL) tb/tb_fft.sv
	vvp -n sim/wave.vvp +wave > /dev/null
	python3 tools/wave.py

clean:
	rm -rf sim/*.vvp sim/*.vcd sim/*.txt synth/*_netlist.v

.PHONY: all sim quick crosscheck bugs formal lint synth compare study png clean
