# Usage:  make sim     -> self-checking testbench, Icarus Verilog (9 configurations, about 10 minutes)
#         make quick   -> only the default configuration
#         make lint    -> Verilator lint, the same 9 configurations
#         make synth   -> Yosys generic synthesis of the default design
#         make bugs    -> inject deliberate bugs, the testbench must catch each
#         make formal  -> proof of coherence (needs Z3: pip install z3-solver)
#         make scaling -> size and logic depth for 2, 4 and 8 cores
#         make png     -> redraw docs/waveform.png
#         make wave    -> open the waveform in GTKWave
#         make clean
TOP     = mesi_system
RTL     = $(wildcard rtl/*.v)
TB      = tb/mesi_env.v tb/tb_mesi.v
WARN    = -Wall -Wno-timescale -Wno-sensitivity-entire-array
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim/tb_mesi.vvp: $(RTL) $(TB)
	@mkdir -p sim
	iverilog -g2012 $(WARN) -s tb_mesi -o $@ $^

sim: sim/tb_mesi.vvp
	vvp $< | tee sim/sim.log
	@grep -q "ALL TESTS PASSED" sim/sim.log

quick: sim/tb_mesi.vvp
	vvp $< +only=0

# The same settings as in tb/tb_mesi.v
lint:
	@set -e; for g in "" "-GPROTO=0" "-GPROTO=2" "-GN=2 -GSETS=4 -GLINE_WORDS=2" "-GN=2 -GSETS=1 -GLINE_WORDS=1 -GDW=8 -GAW=6" \
	  "-GN=3 -GSETS=2 -GLINE_WORDS=8 -GDW=64 -GPROTO=2" "-GN=8 -GLINE_WORDS=8" "-GN=5 -GSETS=16 -GDW=16 -GPROTO=0" "-GN=8 -GSETS=1 -GPROTO=2"; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME $$g --top-module $(TOP) $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF.*_ " synth/yosys.log | tail -6

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

formal:
	bash tools/formal.sh | tee sim/formal.log

scaling:
	bash tools/scaling.sh | tee synth/scaling.log

png:
	@mkdir -p sim docs
	iverilog -g2012 $(WARN) -s tb_wave -o sim/tb_wave.vvp $(RTL) tb/tb_wave.v
	vvp sim/tb_wave.vvp
	python3 tools/vcd2png.py sim/mesi.vcd docs/waveform.png 35 325 clk state0 state1 bus req0 cmd0 req1 cmd1 done0 rdata0 done1 rdata1

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim quick lint synth bugs formal scaling png wave clean
