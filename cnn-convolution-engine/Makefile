# Usage:  make sim      -> self-checking testbench, Icarus Verilog (1 to 2 minutes)
#         make long     -> the same tests with many more random cases (Verilator)
#         make onnx     -> 600 random layers against ONNX Runtime
#         make digits   -> classify 400 handwritten digits on the RTL, redraw docs/digits.png
#         make train    -> train and quantise the digit network again (not needed for the above)
#         make bench    -> clocks and multiplier use for 1 to 16 lanes
#         make bugs     -> inject deliberate bugs, the testbench must catch each
#         make lint     -> Verilator lint, 6 configurations
#         make synth    -> Yosys generic synthesis, memories kept as blocks
#         make fpga     -> LUTs, DSPs, block RAMs and clock estimate for a Lattice ECP5
#         make png      -> redraw docs/waveform.png (after make sim)
#         make wave     -> open waveform in GTKWave
#         make clean
TOP     = conv_engine
RTL     = $(wildcard rtl/*.v)
TB      = tb/tb_conv.v tb/cnn_env.v
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -DNR=12 -s tb_conv -o sim/tb_conv.vvp $(RTL) $(TB)
	vvp sim/tb_conv.vvp +wave | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

long:
	@mkdir -p obj_dir sim
	verilator --binary --timing -j 2 -O3 -DNR=2000 -Wno-fatal -Wno-lint -Wno-style -Wno-TIMESCALEMOD -Wno-WAITCONST \
	  --top-module tb_conv --Mdir obj_dir/tb $(RTL) $(TB) > obj_dir/build.log 2>&1
	obj_dir/tb/Vtb_conv | grep -v finish | tee sim/long.log
	@grep -q "ALL TESTS PASSED" sim/long.log

onnx:
	@mkdir -p sim
	python3 tools/check_onnx.py | tee sim/onnx.log

digits:
	@mkdir -p sim docs
	python3 tools/run_digits.py | tee sim/digits.log

train:
	python3 tools/train_digits.py

bench:
	@mkdir -p sim
	python3 tools/bench.py | tee sim/bench.log

bugs:
	@mkdir -p sim
	python3 tools/bug_injection.py | tee sim/bugs.log

lint:
	set -e; for c in "4 32 32 1024 256 512" "1 16 16 256 256 64" "2 5 11 64 30 40" "8 20 24 300 50 100" "16 8 48 128 24 256" "1 1 1 16 2 8"; do set -- $$c; \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -GPO=$$1 -GMAXCIN=$$2 -GMAXCOUT=$$3 -GLBD=$$4 -GWDEPTH=$$5 -GPLD=$$6 --top-module $(TOP) $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -lib rtl/ram_1r1w.v; read_verilog -sv $(filter-out rtl/ram_1r1w.v,$(RTL)); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|DFF|ram_1r1w" synth/yosys.log | tail -12

fpga:
	@mkdir -p obj_dir synth
	yosys -q -p "read_verilog -sv $(RTL); synth_ecp5 -top $(TOP) -json obj_dir/fpga.json"
	for s in 1 2 3 4 5; do nextpnr-ecp5 --85k --package CABGA756 --json obj_dir/fpga.json --lpf-allow-unconstrained --freq 150 --timing-allow-fail --seed $$s > obj_dir/pnr$$s.log 2>&1; done
	@(grep -E "TRELLIS_(COMB|FF|RAMW): |DP16KD: |MULT18X18D: " obj_dir/pnr1.log; \
	  for s in 1 2 3 4 5; do echo "placement seed $$s: $$(grep 'Max frequency' obj_dir/pnr$$s.log | tail -1 | grep -oE '[0-9.]+ MHz' | head -1)"; done) | tee synth/fpga.log

png:
	python3 tools/vcd2png.py sim/conv.vcd docs/waveform.png 550 850 clk s_ready s_data win_valid win_take iss_valid iss_ci iss_wa land ser_n m_valid m_data

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v obj_dir

.PHONY: all sim long onnx digits train bench bugs lint synth fpga png wave clean
