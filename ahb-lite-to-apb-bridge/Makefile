# Usage:  make sim     -> self-checking testbench, Icarus Verilog (10 configurations, some minutes)
#         make quick   -> only the default configuration
#         make lint    -> Verilator lint, the same 10 configurations
#         make synth   -> Yosys generic synthesis of the default design
#         make bugs    -> inject deliberate bugs, the testbench must catch each
#         make formal  -> proof of the bus rules and the data path (needs Z3: pip install z3-solver)
#         make cocotb  -> check against other people's bus models (pip install cocotb cocotbext-ahb cocotbext-apb)
#         make paths   -> area, logic depth and input-to-output paths of both latency settings
#         make png     -> redraw docs/waveform.png
#         make wave    -> open waveform in GTKWave
#         make clean
TOP     = ahb_apb_bridge
TB      = tb_ahb_apb_bridge
RTL     = $(wildcard rtl/*.v)
ENV     = tb/ahb_lite_checker.v tb/apb_checker.v tb/bridge_env.v
WARN    = -Wall -Wno-timescale -Wno-sensitivity-entire-array
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim/$(TB).vvp: $(RTL) $(ENV) tb/$(TB).v
	@mkdir -p sim
	iverilog -g2012 $(WARN) -s $(TB) -o $@ $^

sim: sim/$(TB).vvp
	vvp $< | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

quick: sim/$(TB).vvp
	vvp $< +only=0

# The same settings as in tb/tb_ahb_apb_bridge.v
lint:
	set -e; for g in "" "-GLOW_LATENCY=1 -GTIMEOUT=8" "-GPOSTED=0 -GTIMEOUT=5" "-GLOW_LATENCY=1 -GPOSTED=0" "-GNSLV=16 -GTIMEOUT=1" \
	  "-GNSLV=16 -GSLV_AW=10 -GLOW_LATENCY=1" "-GNSLV=2 -GSLV_AW=8 -GTIMEOUT=16" "-GNSLV=3 -GSLV_AW=16 -GLOW_LATENCY=1 -GTIMEOUT=3" \
	  "-GNSLV=1 -GTIMEOUT=7" "-GNSLV=11 -GLOW_LATENCY=1 -GTIMEOUT=2"; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL $$g --top-module $(TOP) $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF.*_ " synth/yosys.log | tail -5

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

formal:
	bash tools/formal.sh | tee sim/formal.log

cocotb:
	python3 tools/run_cocotb.py 2>/dev/null | grep -E "^COCOTB" | tee sim/cocotb.log

paths:
	@bash tools/paths.sh | tee synth/paths.log

png:
	@mkdir -p sim docs
	iverilog -g2012 $(WARN) -s tb_wave -o sim/tb_wave.vvp $(RTL) $(ENV) tb/tb_wave.v
	vvp sim/tb_wave.vvp
	python3 tools/vcd2png.py sim/bridge.vcd docs/waveform.png 75 325 hclk htrans haddr hwrite hwdata hreadyout hresp hrdata \
	  psel penable paddr pwrite pwdata pstrb pready pslverr

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim quick lint synth bugs formal cocotb paths png wave clean
