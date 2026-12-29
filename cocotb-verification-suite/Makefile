# Needs: Icarus Verilog, Verilator, Yosys, and  pip install -r requirements.txt
#         tcpdump is optional (one test compares the design with it)
#
# Usage:  make sim    -> full regression: 7 configurations, 5 seeds, merged coverage
#         make quick  -> the same with 1 seed
#         make bugs   -> inject deliberate bugs, the tests must catch each
#         make lint   -> Verilator lint, 3 configurations
#         make synth  -> Yosys synthesis of the default design: generic cells and Xilinx 7-series
#         make png    -> run the demo test and redraw docs/waveform.png
#         make clean
TOP    = pkt_filter_top
RTL    = $(wildcard rtl/*.v)
PYTHON = python3
SEEDS  = 5
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	$(PYTHON) tb/run.py --seeds $(SEEDS)

quick:
	$(PYTHON) tb/run.py --seeds 1

bugs:
	$(PYTHON) tb/bugs.py

lint:
	set -e; for g in "-GNRULES=4 -GAW=9 -GCNT_W=32" "-GNRULES=8 -GAW=5 -GCNT_W=4" "-GNRULES=1 -GAW=7 -GCNT_W=16"; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME $$g --top-module $(TOP) $(RTL); done
	@echo "lint clean"

# The hierarchy is kept, so that the packet RAM is reported on its own
synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	yosys -q -l synth/xilinx.log -p "read_verilog $(RTL); synth_xilinx -flatten -top $(TOP); check -assert; stat"
	@$(PYTHON) tools/area.py synth/yosys.log synth/xilinx.log | tee synth/area.txt

png:
	$(PYTHON) tb/run.py --only demo_waves --seeds 1
	$(PYTHON) tools/vcd2png.py sim/build/demo_waves_s1/dump.vcd docs/waveform.png 1020 1340 clk s_axis_tvalid s_axis_tdata s_axis_tlast \
	  p_done p_csum_bad v_reason level e_commit e_drop m_axis_tvalid m_axis_tdata m_axis_tlast

clean:
	rm -rf sim/build synth/*_netlist.v

.PHONY: all sim quick bugs lint synth png clean
