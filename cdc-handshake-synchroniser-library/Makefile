# Usage:  make sim      -> self-checking testbench, 6 configurations (Icarus Verilog, 2 minutes)
#         make lessons  -> measured mistakes and margins (2 minutes)
#         make check    -> structural clock-crossing check of the library and of the bad examples
#         make formal   -> unbounded proofs with Yosys and ABC (4 minutes)
#         make bugs     -> deliberate bugs against all checks (10 minutes)
#         make lint     -> Verilator lint
#         make synth    -> Yosys synthesis, size table, then the testbench on the netlist
#         make mtbf     -> synchroniser failure rate for example numbers
#         make png      -> redraw docs/waveform.png
#         make wave     -> open waveform in GTKWave
#         make clean
TOP     = cdc_lib_top
RTL     = $(wildcard rtl/*.v)
# the testbench replaces these two files by models
DUT     = $(filter-out rtl/cdc_sync.v rtl/cdc_net.v,$(RTL))
MODELS  = tb/cdc_sync_model.v tb/cdc_net_model.v
TBSRC   = tb/cdc_cfg.v tb/stream_env.v tb/tb_cdc.v
IV      = iverilog -g2012 -Wall -Wno-timescale -s cdc_cfg
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint check synth

# STAGES DW CW EW SEED, and last the real RTL files with ideal flops
sim:
	@mkdir -p sim; rm -f sim/sim.log
	set -e; for c in "2 8 8 4 1" "3 1 1 2 2" "4 32 5 3 3" "2 16 12 6 4" "3 8 8 4 5"; do set -- $$c; \
	  $(IV) -s tb_cdc -Ptb_cdc.STAGES=$$1 -Ptb_cdc.DW=$$2 -Ptb_cdc.CW=$$3 -Ptb_cdc.EW=$$4 -Ptb_cdc.SEED=$$5 -o sim/tb.vvp $(DUT) $(MODELS) $(TBSRC); \
	  vvp -n sim/tb.vvp | grep -v finish | tee -a sim/sim.log; done
	$(IV) -s tb_cdc -o sim/tb.vvp $(RTL) $(TBSRC)
	(echo "Original RTL files, ideal flops and wires"; vvp -n sim/tb.vvp +plain) | grep -v finish | tee -a sim/sim.log
	@test `grep -c "ALL TESTS PASSED" sim/sim.log` = 6

lessons:
	@mkdir -p sim
	$(IV) -s tb_lessons -o sim/lessons.vvp $(DUT) $(MODELS) tb/cdc_cfg.v tb/naive_cdc.v tb/tb_lessons.v
	vvp -n sim/lessons.vvp | grep -v finish | tee sim/lessons.log
	@grep -q "AS EXPECTED" sim/lessons.log

check:
	@mkdir -p sim
	bash tools/cdc_check.sh | tee sim/cdc_check.log

formal:
	@mkdir -p sim
	bash formal/prove.sh | tee sim/formal.log
	@grep -q "ALL PROOFS AS EXPECTED" sim/formal.log

bugs:
	@mkdir -p sim
	bash tools/bug_injection.sh | tee sim/bugs.log
	@grep -q "ALL BUGS CAUGHT" sim/bugs.log

lint:
	set -e; for s in 2 3 4; do for w in 1 8; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -GSTAGES=$$s -GDW=$$w -GCW=$$w --top-module $(TOP) $(RTL); done; done
	@echo "lint clean"

synth:
	@mkdir -p synth sim
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	bash tools/compare.sh | tee synth/size.log
	iverilog -g2012 -DNETLIST -s tb_cdc -s cdc_cfg -o sim/net.vvp synth/$(TOP)_netlist.v `dirname \`which yosys\``/../share/yosys/simcells.v $(TBSRC)
	vvp -n sim/net.vvp +plain | grep -v finish | tee synth/netlist_sim.log
	@grep -q "ALL TESTS PASSED" synth/netlist_sim.log

mtbf:
	python3 tools/mtbf.py

png:
	$(IV) -s tb_wave -o sim/wave.vvp $(DUT) $(MODELS) tb/cdc_cfg.v tb/tb_wave.v
	vvp -n sim/wave.vvp
	python3 tools/make_waveform.py

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim lessons check formal bugs lint synth mtbf png wave clean
