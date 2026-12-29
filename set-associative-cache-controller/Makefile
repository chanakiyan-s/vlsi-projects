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

png:
	python3 tools/vcd2png.py sim/cache.vcd docs/waveform.png 450 610 clk cpu_req_valid cpu_req_ready cpu_req_addr state evt_miss mem_req_valid mem_req_we mem_req_addr mem_wvalid mem_wdata mem_wlast mem_rvalid mem_rdata cpu_resp_valid cpu_resp_rdata

wave:
	gtkwave sim/*.vcd &

lint:
	verilator --lint-only -Wall -Wno-DECLFILENAME $(RTL) --top-module $(TOP)
	verilator --lint-only -Wall -Wno-DECLFILENAME -GREPL=1 $(RTL) --top-module $(TOP)
	verilator --lint-only -Wall -Wno-DECLFILENAME -GWAYS=1 -GSETS=64 $(RTL) --top-module $(TOP)
	verilator --lint-only -Wall -Wno-DECLFILENAME -GWAYS=8 -GSETS=8 -GREPL=1 $(RTL) --top-module $(TOP)

# The RAMs become SRAM macros or block RAM in a real chip, so they are kept as
# black boxes and the report counts only the controller itself.
synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); hierarchy -check -top $(TOP); blackbox *cache_ram*; synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF|cache_ram" synth/yosys.log | tail -12

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim bugs png wave synth lint clean
