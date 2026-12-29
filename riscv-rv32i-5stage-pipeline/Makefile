# Usage:  make sim    -> compile + run self-checking testbench (Icarus Verilog)
#         make wave   -> open waveform in GTKWave
#         make synth  -> Yosys generic synthesis + cell/area statistics
#         make lint   -> Verilator lint
#         make clean
TOP     = riscv_core
TB      = tb_riscv_soc
RTL     = $(wildcard rtl/*.v)
TBSRC   = $(wildcard tb/*.v)
SYNTH_RTL = $(filter-out rtl/memories.v rtl/riscv_soc.v,$(RTL))

all: sim synth

sw/program.hex: sw/test.S sw/rvasm.py
	python3 sw/rvasm.py sw/test.S sw/program.hex sw/program.lst

trace: sw/program.hex
	iverilog -g2012 -Irtl -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp sim/$(TB).vvp +trace | head -80

sim: sw/program.hex
	@mkdir -p sim
	iverilog -g2012 -Wall -Irtl -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp sim/$(TB).vvp | tee sim/sim.log

wave:
	gtkwave sim/*.vcd &

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -Irtl $(SYNTH_RTL); synth -flatten -top $(TOP); stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -6

lint:
	verilator --lint-only -Irtl -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL $(RTL) --top-module riscv_soc

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*

.PHONY: all sim wave synth lint clean
