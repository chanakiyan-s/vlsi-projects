# Usage:  make sim      -> self-checking testbench, Icarus Verilog (about 4 minutes)
#         make soak     -> the same testbench in Verilator, 5 configurations, longer random tests (2 minutes)
#         make monitor  -> real modes against edid-decode and numpy, redraws docs/screens.png (2 minutes)
#         make formal   -> proof of the timing generator for all legal timings
#         make bugs     -> inject deliberate bugs, the checks must catch each
#         make lint     -> Verilator lint
#         make synth    -> Yosys generic synthesis
#         make fpga     -> size and clock estimate for an iCE40 HX8K
#         make font     -> rebuild rtl/font_rom.v from tools/font.txt
#         make png      -> redraw docs/waveform.png (after make sim)
#         make wave     -> open waveform in GTKWave
#         make clean
TOP     = vga_controller
RTL     = $(wildcard rtl/*.v)
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -s tb_vga -o sim/tb_vga.vvp $(RTL) tb/tb_vga.v
	vvp sim/tb_vga.vvp +wave | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

# CW BOX STEP SEED
soak:
	@mkdir -p obj_dir sim; rm -f sim/soak.log
	set -e; for c in "8 32 29 11" "8 64 4 12" "4 32 29 13" "5 33 1 14" "1 16 40 15"; do set -- $$c; \
	  verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style --top-module tb_vga -GCW=$$1 -GBOX=$$2 -GSTEP=$$3 -GSEED=$$4 -GSOAK=150 \
	    --Mdir obj_dir/soak$$4 $(RTL) tb/tb_vga.v > obj_dir/build.log 2>&1; \
	  echo "== CW=$$1 BOX=$$2 STEP=$$3 SEED=$$4" | tee -a sim/soak.log; \
	  obj_dir/soak$$4/Vtb_vga | grep -E "ERR|clocks compared|errors:|PASSED|FAILED|TIMEOUT" | tee -a sim/soak.log; done
	@test `grep -c "ALL TESTS PASSED" sim/soak.log` = 5

monitor:
	@mkdir -p obj_dir sim docs
	verilator --cc --exe --build -O3 --top-module $(TOP) --Mdir obj_dir/cap $(RTL) $(CURDIR)/tools/capture.cpp > obj_dir/build.log
	python3 tools/check_monitor.py | tee sim/monitor.log

formal:
	@mkdir -p sim
	bash tools/formal.sh | tee sim/formal.log

bugs:
	@mkdir -p sim
	bash tools/bug_injection.sh | tee sim/bugs.log

lint:
	set -e; for cw in 8 4 1; do verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -GCW=$$cw --top-module $(TOP) $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -top $(TOP); stat; flatten; opt_clean; check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -4

fpga:
	@mkdir -p obj_dir synth
	yosys -q -p "read_verilog $(RTL); chparam -set CW 4 $(TOP); synth_ice40 -device hx -top $(TOP) -json obj_dir/fpga.json"
	nextpnr-ice40 --hx8k --package ct256 --json obj_dir/fpga.json --pcf-allow-unconstrained --freq 150 --timing-allow-fail --seed 1 > obj_dir/pnr.log 2>&1
	@grep -E "ICESTORM_LC: |Max frequency" obj_dir/pnr.log | sed "2d" | sed "s/^[A-Za-z]*: *//" | tee synth/fpga.log

font:
	python3 tools/make_font.py

png:
	python3 tools/make_waveform.py

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v obj_dir

.PHONY: all sim soak monitor formal bugs lint synth fpga font png wave clean
