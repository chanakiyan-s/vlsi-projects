# Usage:  make sim     -> self-checking testbenches: dividers, muxes, clock generator (Icarus Verilog, about 2 minutes)
#         make gl      -> the clock generator testbench on synthesised gates with random delays
#         make lint    -> Verilator lint of every top module
#         make synth   -> Yosys generic synthesis
#         make bugs    -> inject deliberate bugs, the testbenches must catch each
#         make formal  -> proofs for the mux and the divider (needs Z3: pip install z3-solver)
#         make png     -> redraw docs/waveform.png and docs/early_sel.png
#         make wave    -> open waveforms in GTKWave
#         make clean
TOP     = clkgen_top
RTL     = $(wildcard rtl/*.v)
# Simulation uses a synchroniser that takes a changed input late at random
RTLJ    = $(filter-out rtl/sync_2ff.v,$(RTL)) tb/sync_2ff_jitter.v
IV      = iverilog -g2012 -Wall -Wno-timescale
SHELL   = /bin/bash -o pipefail

all: sim gl lint synth

sim:
	@mkdir -p sim
	$(IV) -s tb_clkdiv -o sim/div.vvp $(RTL) tb/tb_clkdiv.v
	$(IV) -s tb_clkmux -o sim/mux.vvp $(RTLJ) tb/tb_clkmux.v tb/clkmux_checker.v tb/clk_src.v
	$(IV) -s tb_clkmux -o sim/mux0.vvp $(RTL) tb/tb_clkmux.v tb/clkmux_checker.v tb/clk_src.v
	$(IV) -s tb_clkgen -o sim/gen.vvp $(RTLJ) tb/tb_clkgen.v tb/clk_src.v
	( echo "== Dividers"; vvp -n sim/div.vvp; \
	  echo "== Muxes, synchronisers with random extra delay"; vvp -n sim/mux.vvp; \
	  echo "== Muxes, plain synchronisers"; vvp -n sim/mux0.vvp; \
	  echo "== Clock generator, RTL"; vvp -n sim/gen.vvp ) | grep -v finish | tee sim/sim.log
	@[ $$(grep -c "PASSED" sim/sim.log) = 4 ] && ! grep -q "ERROR\|FAILED" sim/sim.log && echo "ALL TESTS PASSED" | tee -a sim/sim.log

gl:
	@mkdir -p sim synth
	bash tools/netlist.sh rtl synth/gl_netlist.v
	iverilog -g2012 -DGL -s tb_clkgen -o sim/gl.vvp synth/gl_netlist.v tb/gl_cells.v tb/tb_clkgen.v tb/clk_src.v
	( echo "== Clock generator, gates with random delays"; vvp -n sim/gl.vvp ) | grep -v finish | tee sim/gl.log
	@grep -q "PASSED" sim/gl.log

lint:
	set -e; for t in clkdiv clkdiv_half clkmux2 clkmux_safe clkgen_top "clkdiv -GW=3 -GFW=2 -GRST_DIV=6" "clkdiv_half -GM=11" "clkmux_safe -GN=5 -GSW=3 -GTIMEOUT=100"; do \
	  verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Irtl --top-module $$t $(RTL); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; \
	  design -reset; read_verilog $(RTL); synth -flatten -top clkmux2; stat; design -reset; read_verilog $(RTL); synth -flatten -top clkmux_safe; stat; \
	  design -reset; read_verilog $(RTL); synth -flatten -top clkdiv; stat; design -reset; read_verilog $(RTL); synth -flatten -top clkdiv_half; stat"
	@grep -A1 -E "design hierarchy" synth/yosys.log | head -3; grep "Number of cells" synth/yosys.log | tail -1

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log
	@! grep -qE "MISSED|NOT" sim/bugs.log

formal:
	bash tools/formal.sh | tee sim/formal.log

png:
	@mkdir -p sim docs
	iverilog -g2012 -s tb_wave -o sim/wave.vvp $(RTL) tb/tb_wave.v
	vvp -n sim/wave.vvp
	python3 tools/vcd2png.py sim/wave.vcd docs/waveform.png 120 520 clk_a clk_b sel en ready clk_src load div_int tick pos neg byp clk_div
	python3 tools/vcd2png.py sim/wave.vcd docs/early_sel.png 700 860 a2 b2 sel2 en0 en1 classic_out

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/gl_netlist.v

.PHONY: all sim gl lint synth bugs formal png wave clean
