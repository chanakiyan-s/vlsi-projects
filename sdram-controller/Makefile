# Usage:  make sim    -> self-checking testbench, Icarus Verilog (12 configurations)
#         make perf   -> speed for different settings and access patterns
#         make bugs   -> inject deliberate bugs, the testbench must catch each
#         make lint   -> Verilator lint, 12 configurations
#         make synth  -> Yosys generic synthesis of the default design
#         make png    -> redraw docs/waveform.png
#         make wave   -> open waveform in GTKWave
#         make clean
TOP     = sdram_ctrl
TB      = tb_sdram
RTL     = $(wildcard rtl/*.v)
TBSRC   = tb/sdram_model.v tb/sdram_env.v tb/tb_model_check.v tb/tb_refresh_unit.v
WARN    = -Wall -Wno-timescale -Wno-sensitivity-entire-array
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 $(WARN) -o sim/$(TB).vvp $(RTL) $(TBSRC) tb/$(TB).v
	vvp sim/$(TB).vvp +wave | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

perf:
	@mkdir -p sim
	iverilog -g2012 $(WARN) -o sim/tb_perf.vvp $(RTL) $(TBSRC) tb/tb_perf.v
	vvp sim/tb_perf.vvp | tee sim/perf.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

# The same settings as in tb/tb_sdram.v
lint:
	set -e; for g in "" "-GCLK_PS=7500 -GCL=3 -GBL=8" "-GBL=1 -GOPEN_PAGE=0 -GROW_W=12 -GCOL_W=8" \
	  "-GBL=2 -GOPEN_PAGE=0 -GDEPTH=2 -GBA_W=1 -GROW_W=11 -GCOL_W=8" "-GDW=32 -GCL=3 -GDEPTH=1 -GROW_W=12 -GCOL_W=8" \
	  "-GDW=8 -GCLK_PS=7500 -GCL=3 -GBL=8 -GOPEN_PAGE=0 -GADDR_MAP=1 -GROW_W=12" "-GCLK_PS=20000 -GDEPTH=2 -GREF_MAX=1" \
	  "-GCLK_PS=6000 -GCL=3 -GREF_MAX=8 -GROW_W=12" "-GBL=1 -GDEPTH=8 -GADDR_MAP=1" "-GCLK_PS=7500 -GBL=2 -GDEPTH=3 -GCOL_W=10" \
	  "-GCLK_PS=6000 -GCL=3 -GOPEN_PAGE=0 -GDW=32 -GROW_W=11" "-GCLK_PS=20000 -GBL=1 -GBA_W=1 -GROW_W=11 -GCOL_W=8"; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME $$g --top-module $(TOP) $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -sv $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -8

png:
	python3 tools/vcd2png.py sim/sdram.vcd docs/waveform.png 280 570 clk req_valid req_ready req_we \
	  cmd_text ba a dq dut.q_valid rsp_valid answer

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim perf bugs lint synth png wave clean
