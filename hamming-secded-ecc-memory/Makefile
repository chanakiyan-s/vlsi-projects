# Usage:  make sim      -> self-checking testbench, Icarus Verilog (about 1 minute)
#         make bugs     -> inject deliberate bugs, the testbench must catch each
#         make prove    -> formal proof of encoder and decoder (Yosys SAT)
#         make study    -> triple and quadruple errors, effect of the scrub rate
#         make compare  -> gates and logic depth, Hamming against Hsiao
#         make lint     -> Verilator lint, 8 configurations
#         make synth    -> Yosys generic synthesis (the RAM stays a black box)
#         make tables   -> regenerate rtl/ecc_tables.vh
#         make png      -> redraw docs/waveform.png (after make sim)
#         make wave     -> open waveform in GTKWave
#         make clean
TOP     = ecc_mem
TB      = tb_ecc
RTL     = $(wildcard rtl/*.v)
LOGIC   = $(filter-out rtl/ecc_ram.v,$(RTL))
TBSRC   = $(wildcard tb/*.v)
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -Irtl -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp sim/$(TB).vvp +wave | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

prove:
	bash tools/prove.sh | tee sim/prove.log

study:
	python3 tools/study.py | tee sim/study.log
	bash tools/scrub_study.sh | tee -a sim/study.log

compare:
	@mkdir -p synth
	bash tools/compare.sh | tee synth/compare.log

lint:
	set -e; for c in "8 4 1 1" "16 5 1 0" "32 8 1 1" "32 8 0 1" "64 10 1 1" "64 10 0 0" "128 6 0 1" "128 6 1 1"; do set -- $$c; \
	  verilator --lint-only -Irtl -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL \
	    -GDW=$$1 -GAW=$$2 -GHSIAO=$$3 -GADDR_ECC=$$4 --top-module $(TOP) $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -lib rtl/ecc_ram.v; read_verilog -Irtl $(LOGIC); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -8

tables:
	python3 tools/gen_tables.py

png:
	python3 tools/vcd2png.py sim/ecc.vcd docs/waveform.png 95 305 clk req_valid req_ready req_we req_addr req_wdata req_wstrb dut.ram_we dut.ram_addr rsp_valid rsp_rdata rsp_ce rsp_ue ce_count ue_count

wave:
	gtkwave sim/ecc.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v obj_dir

.PHONY: all sim bugs prove study compare lint synth tables png wave clean
