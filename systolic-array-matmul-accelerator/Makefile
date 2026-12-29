# Usage:  make sim    -> compile + run self-checking testbench (Icarus Verilog)
#         make wave   -> open waveform in GTKWave
#         make synth  -> Yosys generic synthesis + cell/area statistics
#         make lint   -> Verilator lint
#         make clean
TOP     = systolic_array
TB      = tb_systolic_array
RTL     = $(wildcard rtl/*.v)
TBSRC   = $(wildcard tb/*.v)

all: sim synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp sim/$(TB).vvp | tee sim/sim.log

wave:
	gtkwave sim/*.vcd &

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -6

lint:
	verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL $(RTL) --top-module $(TOP)

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*

.PHONY: all sim wave synth lint clean
