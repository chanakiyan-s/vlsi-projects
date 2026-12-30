# Usage:  make formal  -> all proofs (Yosys, yosys-abc, yosys-smtbmc and cvc5), about 4 minutes
#         make sim     -> self-checking simulation of 27 sizes (Icarus Verilog)
#         make bugs    -> plant bugs, compare simulation and formal
#         make lint    -> Verilator lint
#         make synth   -> Yosys generic synthesis
#         make png     -> redraw docs/waveform.png and docs/counterexample.png
#         make wave    -> open the waveform in GTKWave
#         make clean
TOP   = stream_merge
RTL   = $(wildcard rtl/*.v)
SHELL = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth formal

sim:
	@mkdir -p sim
	bash tools/run_sim.sh | tee sim/sim.log

formal:
	python3 formal/prove.py | tee formal/formal.log

bugs:
	@mkdir -p sim
	python3 formal/mutants.py | tee sim/bugs.log

LINT = verilator --lint-only -Wall -Wno-DECLFILENAME --top-module
lint:
	for d in 1 2 3 4 5 8; do $(LINT) sync_fifo -GDEPTH=$$d rtl/sync_fifo.v || exit 1; done
	for n in 1 2 3 4 5 8; do $(LINT) rr_arbiter -GN=$$n rtl/rr_arbiter.v || exit 1; done
	for n in 1 2 3 4 8; do $(LINT) $(TOP) -GN=$$n $(RTL) || exit 1; done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v"
	@grep -E "Number of cells|_DFF|LATCH" synth/yosys.log | tail -8

png:
	@mkdir -p docs
	iverilog -g2012 -Iformal -Ptb_merge.N=2 -Ptb_merge.DEPTH=2 -Ptb_merge.CLOCKS=1000 -s tb_merge -o sim/m.vvp $(RTL) formal/merge_checker.v tb/tb_merge.v
	vvp -n sim/m.vvp +vcd
	python3 tools/vcd2png.py sim/merge.vcd docs/waveform.png 0 230 dut.clk dut.rst_n dut.in_valid dut.in_ready dut.in_data dut.u_arb.req dut.u_arb.held dut.gnt dut.out_valid dut.out_ready dut.out_src dut.out_data chk.t_on chk.t_ahead chk.t_left
	python3 formal/counterexample.py

wave: png
	gtkwave sim/merge.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim formal bugs lint synth png wave clean
