# Usage:  make sim     -> self-checking predictor testbench, 8 configurations (Icarus Verilog)
#         make cpu     -> RV32I pipeline with the predictor: benchmarks and random programs
#                         against an instruction set simulator, CPI table
#         make bugs    -> inject deliberate bugs, a test must catch each
#         make lint    -> Verilator lint, predictor in 6 configurations, and the CPU
#         make synth   -> Yosys generic synthesis of the default predictor
#         make compare -> gates, flip-flops and logic depth of several configurations
#         make png     -> redraw docs/waveform.png (after make sim)
#         make wave    -> open waveform in GTKWave
#         make clean
TOP     = branch_predictor
TB      = tb_branch_predictor
RTL     = $(wildcard rtl/*.v)
TBSRC   = tb/bp_ref.v tb/bp_env.v tb/tb_branch_predictor.v
CPU     = $(filter-out cpu/memories.v,$(wildcard cpu/*.v))
SHELL   = /bin/bash -o pipefail
LINT    = verilator --lint-only -Wall -Wno-DECLFILENAME --unroll-count 2048 -Irtl
export PYTHONDONTWRITEBYTECODE = 1

all: sim cpu lint synth

sim:
	@mkdir -p sim
	iverilog -g2012 -Wall -Wno-timescale -Wno-sensitivity-entire-array -Irtl -o sim/$(TB).vvp $(RTL) $(TBSRC)
	vvp sim/$(TB).vvp +wave | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

cpu:
	python3 tools/run_cpu.py 200 | tee sim/cpu.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

# UNUSEDSIGNAL is off for the CPU only: the original core leaves some decoder outputs open
lint:
	set -e; for p in 0 1 2; do $(LINT) --top-module $(TOP) -GPRED=$$p $(RTL); done
	$(LINT) --top-module $(TOP) -GPCW=20 -GBHT_AW=4 -GGHR_W=4 -GBTB_SET_AW=1 -GBTB_WAYS=1 -GBTB_TAG_W=3 -GRAS_AW=1 $(RTL)
	$(LINT) --top-module $(TOP) -GPCW=16 -GBHT_AW=10 -GGHR_W=10 -GBTB_SET_AW=3 -GBTB_WAYS=4 -GRAS_AW=2 -GPRED=1 $(RTL)
	$(LINT) --top-module $(TOP) -GBHT_AW=7 -GGHR_W=3 -GBTB_SET_AW=3 -GBTB_WAYS=3 -GBTB_TAG_W=6 -GRAS_AW=2 $(RTL)
	$(LINT) --top-module bp_classify rtl/bp_classify.v
	$(LINT) -Wno-UNUSEDSIGNAL -Icpu --top-module riscv_core_bp $(RTL) $(CPU)
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog -sv -Irtl $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF" synth/yosys.log | tail -6

compare:
	@mkdir -p synth
	bash tools/compare.sh | tee synth/compare.log

png:
	python3 tools/vcd2png.py sim/bp.vcd docs/waveform.png 25 225 clk if_valid w_if_pc pred_taken w_pred_next ex_valid w_ex_pc ex_type ex_taken mispredict w_redirect d_cnt

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim cpu bugs lint synth compare png wave clean
