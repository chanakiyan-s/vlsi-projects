# Usage:  make sim      -> self-checking testbench, Icarus Verilog (a few minutes)
#         make long     -> the same tests with many more random layers (Verilator)
#         make onnx     -> 600 random layers against ONNX Runtime
#         make digits   -> digit recognition on the RTL, clocks for batch sizes 1 to 16
#         make prove    -> SAT proof of the rounding and clamping unit (Yosys)
#         make bugs     -> inject deliberate bugs, the testbench must catch each
#         make lint     -> Verilator lint, 6 configurations
#         make synth    -> Yosys generic synthesis, memories kept as blocks
#         make area     -> size of the array and of the lanes for both ways of weight loading
#         make png      -> redraw docs/waveform.png (after make sim)
#         make wave     -> open waveform in GTKWave
#         make clean
TOP     = tpu_top
RTL     = $(sort $(wildcard rtl/*.v))
TB      = tb/tb_tpu.v tb/tpu_env.v
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -s tb_tpu -o sim/tb_tpu.vvp $(RTL) $(TB)
	vvp sim/tb_tpu.vvp +wave | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

long:
	@mkdir -p obj_dir sim
	verilator --binary --timing -j 2 -O3 -DNR=300 -Wno-fatal -Wno-lint -Wno-style -Wno-TIMESCALEMOD -Wno-WAITCONST \
	  --top-module tb_tpu --Mdir obj_dir/tb $(RTL) $(TB) > obj_dir/build.log 2>&1
	obj_dir/tb/Vtb_tpu | grep -v finish | tee sim/long.log
	@grep -q "ALL TESTS PASSED" sim/long.log

onnx:
	@mkdir -p sim obj_dir
	python3 tools/check_onnx.py | tee sim/onnx.log

digits:
	@mkdir -p sim obj_dir
	python3 tools/run_digits.py | tee sim/digits.log

prove:
	@mkdir -p sim
	python3 tools/prove.py | tee sim/prove.log

bugs:
	@mkdir -p sim
	python3 tools/bug_injection.py | tee sim/bugs.log

lint:
	set -e; for c in "8 1 8 9 5 6 6" "8 0 8 9 5 6 6" "4 1 7 7 3 5 4" "4 0 8 6 2 4 5" "16 1 7 8 3 6 5" "32 0 10 11 4 8 6"; do set -- $$c; \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -GN=$$1 -GFAST=$$2 -GUAW=$$3 -GWAW=$$4 -GQAW=$$5 -GMAW=$$6 -GBW=$$7 --top-module $(TOP) $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -lib rtl/ram_1r1w.v; read_verilog -sv $(filter-out rtl/ram_1r1w.v,$(RTL)); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|DFF|ram_1r1w" synth/yosys.log | tail -12

area:
	@mkdir -p synth
	python3 tools/area.py | tee synth/area.log

png:
	python3 tools/vcd2png.py sim/tpu.vcd docs/waveform.png 1670 2110 clk ld_act ld_row sh_full iss_act iss_swap iss_m iss_addr iss_first iss_last res_we res_data

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v obj_dir

.PHONY: all sim long onnx digits prove bugs lint synth area png wave clean
