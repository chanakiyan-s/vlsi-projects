# Usage:  make sim        -> self-checking testbench, Icarus Verilog
#         make fpu        -> compare with the floating-point unit of this computer (Verilator)
#         make prove      -> formal proofs for all inputs (Yosys + ABC)
#         make bugs       -> inject deliberate bugs, the testbench must catch each
#         make lint       -> Verilator lint, 14 configurations
#         make synth      -> Yosys generic synthesis of the default design
#         make compare    -> gates, flip-flops and logic depth
#         make png        -> redraw docs/waveform.png
#         make wave       -> open waveform in GTKWave
#         make clean
TOP     = fp_adder
TB      = tb_fp
RTL     = $(wildcard rtl/*.v)
TBSRC   = $(wildcard tb/*.v)
FPU_N   = 100000000
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp sim/$(TB).vvp +wave | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

fpu:
	@mkdir -p obj_dir sim
	set -e; for d in 0 1; do \
	  verilator --cc --exe --build -O3 -CFLAGS "-O2 -frounding-math" -GDUAL=$$d \
	    --top-module $(TOP) --Mdir obj_dir/f32_$$d $(RTL) $(CURDIR)/tools/check_fpu.cpp > obj_dir/build.log; \
	  verilator --cc --exe --build -O3 -CFLAGS "-O2 -frounding-math -DF64" -GDUAL=$$d -GEW=11 -GFW=52 \
	    --top-module $(TOP) --Mdir obj_dir/f64_$$d $(RTL) $(CURDIR)/tools/check_fpu.cpp > obj_dir/build.log; \
	done
	set -e; for x in f32_0 f32_1 f64_0 f64_1; do \
	  echo -n "DUAL=$${x: -1} "; obj_dir/$$x/V$(TOP) $(FPU_N); done | tee sim/fpu.log

prove:
	bash tools/prove.sh | tee sim/prove.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

lint:
	set -e; for d in 0 1; do for f in "8 23" "11 52" "5 10" "8 7" "5 2" "3 2" "2 3"; do set -- $$f; \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -GDUAL=$$d -GEW=$$1 -GFW=$$2 --top-module $(TOP) $(RTL); \
	done; done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -sv $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -6

compare:
	@mkdir -p synth
	bash tools/compare.sh | tee synth/compare.log

png:
	python3 tools/vcd2png.py sim/fp.vcd docs/waveform.png 10 130 clk rst_n in_valid a b sub rm dut.g_dual.u_core.near2 out_valid result flags

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v obj_dir

.PHONY: all sim fpu prove bugs lint synth compare png wave clean
