# Usage:  make sim    -> compile + run self-checking testbench (Icarus Verilog)
#         make bugs   -> inject deliberate bugs, check that the testbench fails
#         make wave   -> open waveform in GTKWave
#         make synth  -> Yosys generic synthesis + cell/area statistics
#         make lint   -> Verilator lint
#         make clean
TOP     = i2c_master
TB      = tb_i2c_master
RTL     = $(wildcard rtl/*.v)
TBSRC   = $(wildcard tb/*.v)

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp sim/$(TB).vvp | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

wave:
	gtkwave sim/*.vcd &

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -8

lint:
	verilator --lint-only -Wall -Wno-DECLFILENAME $(RTL) --top-module $(TOP)

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim bugs wave synth lint clean
