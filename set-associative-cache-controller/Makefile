# Usage:  make sim    -> compile + run self-checking testbench (Icarus Verilog)
#         make bugs   -> inject deliberate bugs, check that the testbench fails
#         make png    -> redraw docs/waveform.png from the simulation
#         make wave   -> open waveform in GTKWave
#         make synth  -> Yosys synthesis of the control logic (RAMs kept as macros)
#         make lint   -> Verilator lint, four parameter sets
#         make clean
TOP     = cache_controller
TB      = tb_cache_controller
RTL     = $(wildcard rtl/*.v)
TBSRC   = $(wildcard tb/*.v)

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -DRAM_COLLISION_X -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp sim/$(TB).vvp | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

wave:
	gtkwave sim/*.vcd &

lint:
	verilator --lint-only -Wall -Wno-DECLFILENAME $(RTL) --top-module $(TOP)
	verilator --lint-only -Wall -Wno-DECLFILENAME -GREPL=1 $(RTL) --top-module $(TOP)
	verilator --lint-only -Wall -Wno-DECLFILENAME -GWAYS=1 -GSETS=64 $(RTL) --top-module $(TOP)
	verilator --lint-only -Wall -Wno-DECLFILENAME -GWAYS=8 -GSETS=8 -GREPL=1 $(RTL) --top-module $(TOP)

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim bugs png wave synth lint clean
