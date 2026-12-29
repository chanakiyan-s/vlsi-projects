# Usage:  make sim    -> compile + run self-checking testbench (Icarus Verilog)
#         make bugs   -> inject deliberate bugs and check that each is caught
#         make power  -> measure switching activity on the gate-level netlists
#         make equiv  -> prove clock-gated = plain ALU with a SAT solver
#         make lint   -> Verilator lint of all variants
#         make synth  -> Yosys generic synthesis
#         make png    -> redraw docs/waveform.png from the simulation
#         make clean
TOP     = lp_alu
TB      = tb_lp_alu
RTL     = $(wildcard rtl/*.v)
TBSRC   = tb/tb_lp_alu.v tb/alu_env.v tb/gclk_mon.v tb/pwr_switch.v
SHELL   = /bin/bash -o pipefail

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp sim/$(TB).vvp +vcd | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

power:
	python3 tools/power.py | tee synth/power.log

equiv:
	bash tools/equiv.sh | tee synth/equiv.log

lint:
	for c in "0 0 0" "0 1 0" "0 2 0" "1 0 0" "1 1 0" "1 2 0" "1 2 1"; do set -- $$c; for w in 4 8 32 64; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -GW=$$w -GGATE=$$1 -GISO=$$2 -GPG=$$3 --top-module $(TOP) $(RTL) || exit 1; \
	done; done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat"
	@grep -E "Number of cells|_DFF|_DLATCH" synth/yosys.log | tail -8

png:
	python3 tools/vcd2png.py sim/$(TOP).vcd docs/waveform.png 1174640 1175040 clk in_valid in_ready op out_valid result dut.g_pg.iso pwr_en rail_ok ack dut.g_pg.gclk dut.g_bank.u_r0.g_icg.gclk dut.u_res.g_icg.gclk

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim bugs power equiv lint synth png clean
