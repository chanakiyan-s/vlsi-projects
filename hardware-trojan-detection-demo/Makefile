# Usage:  make sim     -> testbench of the trusted design, then the trojan experiments (about 1 minute)
#         make lint    -> Verilator lint
#         make synth   -> Yosys synthesis of the core with its guard, and of the core alone
#         make detect  -> all detection methods and the summary table (about 10 minutes)
#         make formal  -> proof that core and guard are correct (about 2 minutes)
#         make bugs    -> inject deliberate bugs, the testbench must catch each
#         make png     -> redraw docs/waveform.png
#         make wave    -> open waveform in GTKWave
#         make clean
# The steps of `make detect` alone: long, scan, power, hunt, summary
TOP     = present80_secure
TB      = tb_present
RTL     = $(wildcard rtl/*.v)
CIPHER  = rtl/present_sbox.v rtl/present_round.v
BAD     = infected/present80_infected.v
IV      = iverilog -g2012 -Wall -Wno-timescale -Itb
SHELL   = /bin/bash -o pipefail
export PYTHONDONTWRITEBYTECODE = 1

all: sim lint synth

sim:
	@mkdir -p sim
	$(IV) -s $(TB) -o sim/$(TB).vvp $(RTL) tb/stream_model.v tb/faulty_core.v tb/$(TB).v
	vvp -n sim/$(TB).vvp | grep -v finish | tee sim/sim.log
	$(IV) -s tb_infected -o sim/tb_infected.vvp $(RTL) $(BAD) tb/tb_infected.v
	vvp -n sim/tb_infected.vvp | grep -v finish | tee sim/infected.log
	@grep -q "TEST PASSED" sim/sim.log && grep -q "TEST PASSED" sim/infected.log

lint:
	verilator --lint-only -Wall --top-module $(TOP) $(RTL)
	@set -e; for t in 0 1 2 3 4 5; do verilator --lint-only -Wall -GTROJAN=$$t --top-module present80_infected $(CIPHER) $(BAD); done
	@echo "lint clean"

synth:
	@mkdir -p synth
	yosys -q -l synth/yosys.log -p "read_verilog $(RTL); synth -flatten -top $(TOP); check -assert; stat; write_verilog -noattr synth/$(TOP)_netlist.v; design -reset; read_verilog $(CIPHER) rtl/present80_core.v; synth -flatten -top present80_core; check -assert; stat"
	@grep -E "^=== |Number of cells|_DFF.*_ " synth/yosys.log | tail -12

detect: sim long scan power hunt summary

long:
	bash tools/long_test.sh 2000000 | tee sim/long_test.log
scan:
	python3 tools/netlist_scan.py | tee sim/netlist_scan.log
power:
	python3 tools/power_scan.py | tee sim/power_scan.log
hunt:
	python3 tools/formal_hunt.py | tee sim/formal_hunt.log
summary:
	python3 tools/summary.py | tee sim/summary.log

formal:
	bash formal/prove.sh | tee sim/formal.log

bugs:
	bash tools/bug_injection.sh | tee sim/bugs.log

png:
	@mkdir -p sim docs
	$(IV) -s tb_wave -o sim/tb_wave.vvp $(RTL) $(BAD) tb/tb_wave.v
	vvp -n sim/tb_wave.vvp
	python3 tools/vcd2png.py sim/tb_wave.vcd docs/waveform.png 0 1340 clk u_in_valid u_in_ready u_g.fsm u_g.cnt c_out_valid c_out_ct u_g.dec u_g.pt u_out_valid u_out_ct alarm

wave:
	gtkwave sim/*.vcd &

clean:
	rm -rf sim/*.vvp sim/*.vcd synth/*_netlist.v

.PHONY: all sim lint synth detect long scan power hunt summary formal bugs png wave clean
