# Usage:  make sim    -> compile + run self-checking testbench (Icarus Verilog)
#         make bugs   -> inject deliberate bugs, check that the testbench fails
#         make png    -> redraw docs/waveform.png from the simulation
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

png:
	python3 tools/vcd2png.py sim/i2c.vcd docs/waveform.png 105000 213700 tb_i2c_master.scl tb_i2c_master.sda a_scl a_sda s0_sda A.cmd_valid dut.seg dut.bit_n A.rsp_valid A.rsp_rdata A.owner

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

.PHONY: all sim bugs png wave synth lint clean
